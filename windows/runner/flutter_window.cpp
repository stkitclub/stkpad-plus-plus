#include "flutter_window.h"

#include <flutter/flutter_engine.h>
#include <flutter/standard_method_codec.h>
#include <flutter_windows.h>
#include <shellapi.h>

#include <filesystem>
#include <fstream>
#include <optional>
#include <string>
#include <vector>

#include "flutter/generated_plugin_registrant.h"

namespace {

// dwData tag used by WM_COPYDATA when a second instance forwards file paths.
constexpr ULONG_PTR kCopyDataOpenFiles = 0x53544B50;  // 'STKP'

std::string WideToUtf8(const std::wstring& wide) {
  if (wide.empty()) return std::string();
  int size = ::WideCharToMultiByte(CP_UTF8, 0, wide.data(),
                                   static_cast<int>(wide.size()), nullptr, 0,
                                   nullptr, nullptr);
  if (size <= 0) return std::string();
  std::string out(static_cast<size_t>(size), '\0');
  ::WideCharToMultiByte(CP_UTF8, 0, wide.data(), static_cast<int>(wide.size()),
                        out.data(), size, nullptr, nullptr);
  return out;
}

}  // namespace

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() { channel_.reset(); }

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  // Restore the persisted window geometry and accept files dropped from
  // Explorer anywhere on the window.
  RestoreWindowPlacement();
  if (HWND hwnd = GetHandle()) {
    ::DragAcceptFiles(hwnd, TRUE);
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());

  channel_ = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      flutter_controller_->engine()->messenger(), "stkpad/platform",
      &flutter::StandardMethodCodec::GetInstance());
  channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        const std::string& method = call.method_name();
        if (method == "takePendingFiles") {
          flutter::EncodableList files;
          for (const auto& path : pending_files_) {
            files.push_back(flutter::EncodableValue(path));
          }
          pending_files_.clear();
          result->Success(flutter::EncodableValue(files));
        } else if (method == "setFullscreen") {
          bool next = !fullscreen_;
          if (const bool* value = std::get_if<bool>(call.arguments())) {
            next = *value;
          }
          SetFullscreen(next);
          result->Success(flutter::EncodableValue(fullscreen_));
        } else if (method == "toggleFullscreen") {
          SetFullscreen(!fullscreen_);
          result->Success(flutter::EncodableValue(fullscreen_));
        } else if (method == "isFullscreen") {
          result->Success(flutter::EncodableValue(fullscreen_));
        } else if (method == "focusWindow") {
          HWND hwnd = GetHandle();
          if (hwnd) {
            if (::IsIconic(hwnd)) ::ShowWindow(hwnd, SW_RESTORE);
            ::SetForegroundWindow(hwnd);
          }
          result->Success();
        } else {
          result->NotImplemented();
        }
      });

  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
    if (start_maximized_) {
      if (HWND hwnd = GetHandle()) {
        ::ShowWindow(hwnd, SW_SHOWMAXIMIZED);
      }
      start_maximized_ = false;
    }
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  SaveWindowPlacement();
  channel_.reset();
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

std::wstring FlutterWindow::WindowStatePath() const {
  wchar_t buffer[MAX_PATH];
  DWORD length = ::GetEnvironmentVariableW(L"LOCALAPPDATA", buffer, MAX_PATH);
  if (length == 0 || length >= MAX_PATH) {
    length = ::GetEnvironmentVariableW(L"APPDATA", buffer, MAX_PATH);
    if (length == 0 || length >= MAX_PATH) return std::wstring();
  }
  std::wstring dir = std::wstring(buffer, length) + L"\\STKPad++";
  ::CreateDirectoryW(dir.c_str(), nullptr);
  return dir + L"\\window_state.txt";
}

void FlutterWindow::RestoreWindowPlacement() {
  HWND hwnd = GetHandle();
  if (!hwnd) return;
  const std::wstring path = WindowStatePath();
  if (path.empty()) return;
  std::ifstream in{std::filesystem::path(path)};
  if (!in) return;
  int x = 0, y = 0, width = 0, height = 0, maximized = 0;
  if (!(in >> x >> y >> width >> height >> maximized)) return;
  if (width < 600 || height < 400) return;
  RECT rect{x, y, x + width, y + height};
  // Never restore a window that is completely off-screen (e.g. a detached
  // monitor was removed since the geometry was saved).
  if (::MonitorFromRect(&rect, MONITOR_DEFAULTTONULL) == nullptr) return;
  ::SetWindowPos(hwnd, nullptr, x, y, width, height,
                 SWP_NOZORDER | SWP_NOACTIVATE);
  start_maximized_ = maximized != 0;
}

void FlutterWindow::SaveWindowPlacement() {
  if (fullscreen_) return;
  HWND hwnd = GetHandle();
  if (!hwnd) return;
  const std::wstring path = WindowStatePath();
  if (path.empty()) return;
  WINDOWPLACEMENT placement{};
  placement.length = sizeof(placement);
  if (!::GetWindowPlacement(hwnd, &placement)) return;
  const RECT& rect = placement.rcNormalPosition;
  const int width = rect.right - rect.left;
  const int height = rect.bottom - rect.top;
  if (width < 600 || height < 400) return;
  std::ofstream out{std::filesystem::path(path), std::ios::trunc};
  if (!out) return;
  out << rect.left << ' ' << rect.top << ' ' << width << ' ' << height << ' '
      << (placement.showCmd == SW_SHOWMAXIMIZED ? 1 : 0);
}

void FlutterWindow::EnqueueIncomingFiles(
    const std::vector<std::string>& files) {
  if (files.empty()) return;
  for (const auto& path : files) {
    pending_files_.push_back(path);
  }
  if (channel_) {
    flutter::EncodableList list;
    for (const auto& path : pending_files_) {
      list.push_back(flutter::EncodableValue(path));
    }
    pending_files_.clear();
    channel_->InvokeMethod(
        "openFiles",
        std::make_unique<flutter::EncodableValue>(std::move(list)));
  }
}

void FlutterWindow::SetFullscreen(bool fullscreen) {
  if (fullscreen == fullscreen_) return;
  HWND hwnd = GetHandle();
  if (!hwnd) {
    fullscreen_ = fullscreen;
    return;
  }

  if (fullscreen) {
    saved_style_ = ::GetWindowLongPtr(hwnd, GWL_STYLE);
    saved_placement_.length = sizeof(saved_placement_);
    ::GetWindowPlacement(hwnd, &saved_placement_);

    HMONITOR monitor = ::MonitorFromWindow(hwnd, MONITOR_DEFAULTTONEAREST);
    MONITORINFO info{};
    info.cbSize = sizeof(info);
    if (::GetMonitorInfo(monitor, &info)) {
      ::SetWindowLongPtr(hwnd, GWL_STYLE,
                         (saved_style_ & ~WS_OVERLAPPEDWINDOW) | WS_POPUP |
                             WS_VISIBLE);
      ::SetWindowPos(hwnd, HWND_TOP, info.rcMonitor.left,
                     info.rcMonitor.top, info.rcMonitor.right - info.rcMonitor.left,
                     info.rcMonitor.bottom - info.rcMonitor.top,
                     SWP_NOOWNERZORDER | SWP_FRAMECHANGED);
    }
  } else {
    ::SetWindowLongPtr(hwnd, GWL_STYLE, saved_style_);
    ::SetWindowPlacement(hwnd, &saved_placement_);
    ::SetWindowPos(hwnd, nullptr, 0, 0, 0, 0,
                   SWP_NOMOVE | SWP_NOSIZE | SWP_NOZORDER | SWP_NOOWNERZORDER |
                       SWP_FRAMECHANGED);
  }

  fullscreen_ = fullscreen;
  if (channel_) {
    channel_->InvokeMethod(
        "fullscreenChanged",
        std::make_unique<flutter::EncodableValue>(fullscreen_));
  }
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // Files dropped from Explorer open as tabs in the running window.
  if (message == WM_DROPFILES) {
    HDROP drop = reinterpret_cast<HDROP>(wparam);
    if (drop != nullptr) {
      const UINT count = ::DragQueryFileW(drop, 0xFFFFFFFF, nullptr, 0);
      std::vector<std::string> files;
      for (UINT i = 0; i < count; i++) {
        const UINT length = ::DragQueryFileW(drop, i, nullptr, 0);
        if (length == 0) continue;
        std::wstring path(static_cast<size_t>(length) + 1, L'\0');
        ::DragQueryFileW(drop, i, path.data(), length + 1);
        path.resize(length);
        const DWORD attrs = ::GetFileAttributesW(path.c_str());
        if (attrs == INVALID_FILE_ATTRIBUTES ||
            (attrs & FILE_ATTRIBUTE_DIRECTORY) != 0) {
          continue;
        }
        files.push_back(WideToUtf8(path));
      }
      ::DragFinish(drop);
      EnqueueIncomingFiles(files);
      return TRUE;
    }
    return FALSE;
  }

  // A second launch ("Open with" on an already running app) forwards file
  // paths to this window through WM_COPYDATA.
  if (message == WM_COPYDATA) {
    auto* cds = reinterpret_cast<const COPYDATASTRUCT*>(lparam);
    if (cds != nullptr && cds->dwData == kCopyDataOpenFiles &&
        cds->lpData != nullptr && cds->cbData >= sizeof(wchar_t)) {
      std::wstring payload(static_cast<const wchar_t*>(cds->lpData),
                           cds->cbData / sizeof(wchar_t));
      std::vector<std::string> files;
      size_t start = 0;
      while (start < payload.size()) {
        size_t end = payload.find(L'\n', start);
        if (end == std::wstring::npos) end = payload.size();
        std::wstring item = payload.substr(start, end - start);
        while (!item.empty() && item.back() == L'\0') item.pop_back();
        if (!item.empty()) files.push_back(WideToUtf8(item));
        start = end + 1;
      }
      EnqueueIncomingFiles(files);
      return TRUE;
    }
    return FALSE;
  }

  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
    case WM_EXITSIZEMOVE:
      SaveWindowPlacement();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
