#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include <string>
#include <vector>

#include "flutter_window.h"
#include "utils.h"

namespace {

constexpr wchar_t kSingleInstanceMutex[] =
    L"Local\\STKPadPlusPlus.SingleInstance";
constexpr wchar_t kWindowClass[] = L"FLUTTER_RUNNER_WIN32_WINDOW";
constexpr ULONG_PTR kCopyDataOpenFiles = 0x53544B50;  // 'STKP'

// Resolves the absolute path of an existing file argument, or returns an empty
// string when the argument is a switch, a directory or does not exist.
std::wstring ResolveFileArgument(const std::wstring& arg) {
  if (arg.empty() || arg[0] == L'-') return std::wstring();
  DWORD attrs = ::GetFileAttributesW(arg.c_str());
  if (attrs == INVALID_FILE_ATTRIBUTES ||
      (attrs & FILE_ATTRIBUTE_DIRECTORY) != 0) {
    return std::wstring();
  }
  wchar_t buffer[MAX_PATH * 4];
  DWORD length = ::GetFullPathNameW(arg.c_str(), MAX_PATH * 4, buffer, nullptr);
  if (length == 0 || length >= MAX_PATH * 4) return std::wstring();
  return std::wstring(buffer, length);
}

std::vector<std::wstring> CollectFileArguments() {
  std::vector<std::wstring> files;
  int argc = 0;
  LPWSTR* argv = ::CommandLineToArgvW(::GetCommandLineW(), &argc);
  if (argv == nullptr) return files;
  for (int i = 1; i < argc; i++) {
    std::wstring resolved = ResolveFileArgument(argv[i]);
    if (!resolved.empty()) files.push_back(std::move(resolved));
  }
  ::LocalFree(argv);
  return files;
}

// Forwards file paths to an already running STKPad++ instance so a second
// "Open with" launches a tab in the existing window instead of a new process.
bool ForwardToExistingInstance(const std::vector<std::wstring>& files) {
  HWND existing = nullptr;
  for (int attempt = 0; attempt < 20 && existing == nullptr; attempt++) {
    existing = ::FindWindowW(kWindowClass, nullptr);
    if (existing == nullptr) {
      ::Sleep(50);
    }
  }
  if (existing == nullptr) return false;

  if (!files.empty()) {
    std::wstring payload;
    for (size_t i = 0; i < files.size(); i++) {
      if (i > 0) payload.push_back(L'\n');
      payload += files[i];
    }
    COPYDATASTRUCT data{};
    data.dwData = kCopyDataOpenFiles;
    data.cbData =
        static_cast<DWORD>((payload.size() + 1) * sizeof(wchar_t));
    data.lpData = const_cast<wchar_t*>(payload.c_str());
    ::SendMessageW(existing, WM_COPYDATA, 0, reinterpret_cast<LPARAM>(&data));
  }

  if (::IsIconic(existing)) {
    ::ShowWindow(existing, SW_RESTORE);
  }
  ::SetForegroundWindow(existing);
  return true;
}

}  // namespace

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t* command_line, _In_ int show_command) {
  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  std::vector<std::wstring> file_arguments = CollectFileArguments();

  // Single-instance behaviour: "Open with" while STKPad++ is already running
  // forwards the file to the existing window.
  HANDLE single_instance =
      ::CreateMutexW(nullptr, FALSE, kSingleInstanceMutex);
  if (single_instance != nullptr &&
      ::GetLastError() == ERROR_ALREADY_EXISTS) {
    if (ForwardToExistingInstance(file_arguments)) {
      ::CloseHandle(single_instance);
      ::CoUninitialize();
      return EXIT_SUCCESS;
    }
    // The previous instance is shutting down; keep this one running.
  }

  flutter::DartProject project(L"data");

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);
  Win32Window::Point origin(10, 10);
  Win32Window::Size size(1360, 860);
  if (!window.Create(L"STKPad++", origin, size)) {
    if (single_instance != nullptr) ::CloseHandle(single_instance);
    ::CoUninitialize();
    return EXIT_FAILURE;
  }
  window.SetQuitOnClose(true);

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  if (single_instance != nullptr) ::CloseHandle(single_instance);
  ::CoUninitialize();
  return EXIT_SUCCESS;
}
