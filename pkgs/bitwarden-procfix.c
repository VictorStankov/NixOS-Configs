// Bitwarden's main process calls prctl(PR_SET_DUMPABLE, 0) at startup to block
// debuggers and memory dumps. That makes /proc/<pid>/root unreadable, and
// xdg-desktop-portal rejects every request it can't identify that way
// ("Unable to open /proc/<pid>/root"), so file save/open dialogs never appear.
// Turn that call into a no-op in the main process only; Chromium's child
// processes (--type=...) keep their own hardening.
#define _GNU_SOURCE
#include <dlfcn.h>
#include <fcntl.h>
#include <stdarg.h>
#include <string.h>
#include <sys/prctl.h>
#include <unistd.h>

static int is_main_process(void) {
  char buf[4096];
  int fd = open("/proc/self/cmdline", O_RDONLY | O_CLOEXEC);
  if (fd < 0) return 0;
  ssize_t n = read(fd, buf, sizeof buf - 1);
  close(fd);
  if (n <= 0) return 0;
  buf[n] = 0;
  for (ssize_t i = 0; i < n; i += strlen(buf + i) + 1) {
    if (strncmp(buf + i, "--type=", 7) == 0) return 0;
  }
  return 1;
}

int prctl(int option, ...) {
  static int (*real)(int, ...);
  if (!real) real = dlsym(RTLD_NEXT, "prctl");
  va_list ap;
  va_start(ap, option);
  unsigned long a2 = va_arg(ap, unsigned long), a3 = va_arg(ap, unsigned long),
                a4 = va_arg(ap, unsigned long), a5 = va_arg(ap, unsigned long);
  va_end(ap);
  if (option == PR_SET_DUMPABLE && a2 == 0 && is_main_process()) return 0;
  return real(option, a2, a3, a4, a5);
}
