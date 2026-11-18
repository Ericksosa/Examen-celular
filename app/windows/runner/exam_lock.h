#ifndef RUNNER_EXAM_LOCK_H_
#define RUNNER_EXAM_LOCK_H_

#include <flutter/binary_messenger.h>
#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>
#include <windows.h>

#include <memory>

// Exam lock for the student mode (Modo Aula, PLAN 2.7), channel
// "examen/lock": "lock" / "state" -> "on" | "none"; "unlock".
//
// While locked: borderless full screen on top of everything, the keys that
// switch apps are swallowed (Win, Alt+Tab, Alt+Esc, Ctrl+Esc, Alt+F4) and
// the window is excluded from screen capture. Ctrl+Alt+Del, Task Manager
// and a second monitor cannot be blocked by an app; the focus events still
// reach the teacher's semaphore.
class ExamLock {
 public:
  ExamLock(flutter::BinaryMessenger* messenger, HWND window);
  ~ExamLock();

  ExamLock(const ExamLock&) = delete;
  ExamLock& operator=(const ExamLock&) = delete;

 private:
  void Lock();
  void Unlock();

  static LRESULT CALLBACK KeyboardHook(int code, WPARAM wparam, LPARAM lparam);

  HWND window_;
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> channel_;
  bool locked_ = false;
  LONG_PTR saved_style_ = 0;
  WINDOWPLACEMENT saved_placement_{sizeof(WINDOWPLACEMENT)};
  static HHOOK hook_;
};

#endif  // RUNNER_EXAM_LOCK_H_
