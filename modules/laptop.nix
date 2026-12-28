# Treat the machine as a server: lid closed, always on. On a laptop the
# battery acts as a built-in UPS. Harmless on a desktop.
{ ... }:
{
  # Closing the lid does nothing.
  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
  };

  # Never sleep, whatever asks for it.
  systemd.targets = {
    sleep.enable = false;
    suspend.enable = false;
    hibernate.enable = false;
    hybrid-sleep.enable = false;
  };

  # The targets above only bind this system's own systemd. A privileged
  # container that runs systemd has its own logind, which sees the closed lid
  # and writes to /sys/power/state itself. That put the machine to sleep on
  # 2026-12-27, and the Nvidia driver did not survive the resume. Without
  # write permission the kernel refuses to open this file, even for root.
  # To allow sleep again until the next boot: chmod 644 /sys/power/state
  systemd.tmpfiles.settings.no-sleep."/sys/power/state".z.mode = "0444";

  # If the last step of a reboot hangs (a stuck driver, say), the hardware
  # watchdog resets the machine after this long. systemd's default is 10min.
  systemd.settings.Manager.RebootWatchdogSec = "2min";

  # Turn the built-in screen off after two idle minutes.
  boot.kernelParams = [ "consoleblank=120" ];

  # Let the CPU clock up at once instead of easing into it. Agents run in
  # short bursts (a git status, a test, a compile) that finish before the
  # default "balance_performance" has ramped up: a git status after a pause
  # takes 2.4 ms instead of 8.3 ms. It costs about 0.6 W at idle. On CPUs
  # without the setting (older ones, VMs) this does nothing.
  systemd.tmpfiles.rules = [
    "w /sys/devices/system/cpu/cpu*/cpufreq/energy_performance_preference - - - - performance"
  ];
}
