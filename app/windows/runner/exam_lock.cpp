#include "exam_lock.h"

#include <flutter/standard_method_codec.h>

#include <string>

#ifndef WDA_EXCLUDEFROMCAPTURE
#define WDA_EXCLUDEFROMCAPTURE 0x00000011
#endif

HHOOK ExamLock::hook_ = nullptr;

ExamLock::ExamLock(flutter::BinaryMessenger* messenger, HWND window)
    : window_(window) {
  channel_ = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      messenger, "examen/lock",
      &flutter::StandardMethodCodec::GetInstance());
  channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        const std::string& method = call.method_name();
        if (method == "lock") {
          Lock();
          result->Success(flutter::EncodableValue(locked_ ? "on" : "none"));
        } else if (method == "state") {
          result->Success(flutter::EncodableValue(locked_ ? "on" : "none"));
        } else if (method == "unlock") {
          Unlock();
          result->Success();
        } else {
          result->NotImplemented();
        }
      });
}

ExamLock::~ExamLock() {
  Unlock();
  channel_->SetMethodCallHandler(nullptr);
}

void ExamLock::Lock() {
  if (locked_ || window_ == nullptr) return;

  // Borderless, on top, covering the monitor the window is on.
  saved_style_ = GetWindowLongPtr(window_, GWL_STYLE);
  GetWindowPlacement(window_, &saved_placement_);
  MONITORINFO monitor{sizeof(MONITORINFO)};
  GetMonitorInfo(MonitorFromWindow(window_, MONITOR_DEFAULTTONEAREST),
                 &monitor);
  SetWindowLongPtr(window_, GWL_STYLE,
                   (saved_style_ & ~WS_OVERLAPPEDWINDOW) | WS_POPUP);
  const RECT& r = monitor.rcMonitor;
  SetWindowPos(window_, HWND_TOPMOST, r.left, r.top, r.right - r.left,
               r.bottom - r.top, SWP_FRAMECHANGED | SWP_SHOWWINDOW);
  SetForegroundWindow(window_);

  // No screenshots or recording of the exam (Windows 10 2004+; ignored on
  // older versions).
  SetWindowDisplayAffinity(window_, WDA_EXCLUDEFROMCAPTURE);

  // Swallow the keys that switch apps. The hook dies with the process, so
  // a crash never leaves the keyboard blocked.
  if (hook_ == nullptr) {
    hook_ = SetWindowsHookEx(WH_KEYBOARD_LL, KeyboardHook,
                             GetModuleHandle(nullptr), 0);
  }
  locked_ = true;
}

void ExamLock::Unlock() {
  if (hook_ != nullptr) {
    UnhookWindowsHookEx(hook_);
    hook_ = nullptr;
  }
  if (!locked_ || window_ == nullptr) return;
  SetWindowDisplayAffinity(window_, WDA_NONE);
  SetWindowLongPtr(window_, GWL_STYLE, saved_style_);
  SetWindowPlacement(window_, &saved_placement_);
  SetWindowPos(window_, HWND_NOTOPMOST, 0, 0, 0, 0,
               SWP_NOMOVE | SWP_NOSIZE | SWP_FRAMECHANGED | SWP_SHOWWINDOW);
  locked_ = false;
}

LRESULT CALLBACK ExamLock::KeyboardHook(int code, WPARAM wparam,
                                        LPARAM lparam) {
  if (code == HC_ACTION) {
    const auto* key = reinterpret_cast<KBDLLHOOKSTRUCT*>(lparam);
    const bool alt = (key->flags & LLKHF_ALTDOWN) != 0;
    const bool ctrl = (GetAsyncKeyState(VK_CONTROL) & 0x8000) != 0;
    const DWORD vk = key->vkCode;
    const bool block = vk == VK_LWIN || vk == VK_RWIN ||
                       (alt && (vk == VK_TAB || vk == VK_ESCAPE ||
                                vk == VK_F4)) ||
                       (ctrl && vk == VK_ESCAPE);
    if (block) return 1;
  }
  return CallNextHookEx(hook_, code, wparam, lparam);
}
