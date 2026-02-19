This document contains some basic exercises for using Bash. It's important to note that this is a work in progress, so new features will be added over time for educational purposes.

Currently, we have two exercises:

Basic Port Scanner in Bash
Description: A TCP port scanner using a Bash script capable of scanning all ports (1–65535) of an IP address and reporting which ones are open through direct connections. The script uses signal handling (Ctrl+C) to cleanly terminate the process.

Objective: To create a simple network diagnostic tool without external dependencies to identify TCP services listening on a target machine. (Currently, we can use other external tools like Nmap.)

For this exercise, we used the following tools:
Bash (shell scripting)
Native TCP connections in Linux (/dev/tcp)
Signal handling in Bash with traps

I designed, implemented, and documented the script; I ensured accurate detection of open ports and robustness against interruptions.

Results:
Understanding of TCP connection handling at the shell level.
Handling interrupts and redirecting error outputs to improve the user experience.
The project serves as a foundation for more advanced network analysis tools.
It is commonly used as an exercise for platforms like https://overthewire.org/wargames/
Repository / Demo:
(https://github.com/AlfredProtocol/RefTools/)

