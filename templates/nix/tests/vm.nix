{ self }:
{
  name = "hello-nix-template-vm";
  nodes.machine = { ... }: {
    imports = [ self.nixosModules.default ];
    services.hello-nix-template.enable = true;
  };
  testScript = ''
    machine.start()
    machine.wait_for_unit("multi-user.target")
    machine.succeed("systemctl start hello-nix-template.service")
    machine.succeed("journalctl -u hello-nix-template.service --no-pager | grep -F 'Hello from a reusable Nix package!'")
  '';
}
