{ pkgs }:
pkgs.writeShellApplication {
  name = "hello-nix-template";
  text = ''
    echo 'Hello from a reusable Nix package!'
  '';
}
