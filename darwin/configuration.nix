{ pkgs, ... }:
{
  nixpkgs.hostPlatform = "aarch64-darwin";

  # Determinate Nix owns the Nix install, its daemon and nix.conf.
  nix.enable = false;

  system.primaryUser = "luken";
  system.stateVersion = 6;
  users.users.luken.home = "/Users/luken";
  # The Herdr app on the phone, over Cloudflare Mesh (WARP to WARP). The
  # laptop's key stays in ~/.ssh/authorized_keys; sshd reads both.
  users.users.luken.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOllImdUPwhiUqd8W+bCLTLN6BupxWGKGzgWtB58Jn9w herdr-mobile"
  ];

  # Writes /etc/zshenv, so Nix's paths reach every zsh, "ssh mac <cmd>" included.
  programs.zsh.enable = true;
  # The release user has no home-manager profile (Q15 a). The gate asserts
  # these by name and exact version (mobile/tool/gate-tool-pins.txt,
  # maestro-check.sh); they are system-wide so the runner's jobs find them at
  # /run/current-system/sw/bin. Same nixpkgs as home.nix, so the versions are
  # the development user's.
  # The terminal font the Herdr app's local settings.json names, as on Linux.
  fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];

  environment.systemPackages = with pkgs; [
    git
    python3
    maestro
    jdk21_headless
    # #463 fact 2 route B: Node for the release user's `npm ci` and Metro.
    # nodejs_22 is 22.23.5 in this flake.lock, the root .node-version pin
    # (nodejs-slim-22.23.5 + its npm 10.9.9 in the dev user's profile).
    nodejs_22
    # #464 TestFlight build: `pod install` as the release user
    # (ios_build_assert_mac requires pod on the runner PATH). The repo
    # pins no CocoaPods version; this flake.lock gives the same 1.17.0
    # the dev user's home-manager profile has.
    cocoapods
  ];
}
