/*
 * Idle stand-in for a game process. Discord only matches running processes by
 * executable name/path, so this just sleeps until it gets SIGTERM.
 *
 * Built freestanding and static (no libc) so the same binary runs on the host
 * and inside a Flatpak runtime with a different glibc.
 */
#if !defined(__x86_64__)
#error "only x86_64 is supported for now"
#endif

void _start(void)
{
    for (;;)
        __asm__("mov $34, %eax; syscall"); /* pause() */
}
