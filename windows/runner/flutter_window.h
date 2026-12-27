#ifndef RUNNER_FLUTTER_WINDOW_H_
#define RUNNER_FLUTTER_WINDOW_H_

#include <flutter/dart_project.h>
#include <flutter/encodable_value.h>
#include <flutter/flutter_view_controller.h>
#include <flutter/method_channel.h>

#include <memory>
#include <string>
#include <vector>

#include "win32_window.h"

// A window that hosts a Flutter view and exposes a small platform channel
// (`stkpad/platform`) for file-open forwarding and borderless full screen.
class FlutterWindow : public Win32Window {
 public:
  // Creates a new FlutterWindow hosting a Flutter view running |project|.
  explicit FlutterWindow(const flutter::DartProject& project);
  virtual ~FlutterWindow();

 protected:
  // Win32Window:
  bool OnCreate() override;
  void OnDestroy() override;
  LRESULT MessageHandler(HWND window, UINT const message, WPARAM const wparam,
                         LPARAM const lparam) noexcept override;

 private:
  // Applies the borderless full-screen state and remembers the window
  // placement so leaving full screen restores the previous geometry.
  void SetFullscreen(bool fullscreen);

  // Queues file paths delivered by another instance ("Open with" while the
  // app is already running) and forwards them to Dart when a handler is ready.
  void EnqueueIncomingFiles(const std::vector<std::string>& files);

  // Restores and persists the normal window geometry (position, size and
  // maximized state) in %LOCALAPPDATA%\STKPad++\window_state.txt.
  void RestoreWindowPlacement();
  void SaveWindowPlacement();
  std::wstring WindowStatePath() const;

  // The project to run.
  flutter::DartProject project_;

  // The Flutter instance hosted by this window.
  std::unique_ptr<flutter::FlutterViewController> flutter_controller_;

  // Platform channel to the Dart side.
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> channel_;

  // File paths received before Dart drained the queue.
  std::vector<std::string> pending_files_;

  // Full-screen state and the placement saved before entering full screen.
  bool fullscreen_ = false;
  LONG_PTR saved_style_ = 0;
  WINDOWPLACEMENT saved_placement_{};

  // True when the persisted geometry asked for a maximized start.
  bool start_maximized_ = false;
};

#endif  // RUNNER_FLUTTER_WINDOW_H_
