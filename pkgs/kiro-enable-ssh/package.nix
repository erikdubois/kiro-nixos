{
  writeShellApplication,
  symlinkJoin,
  runCommand,
  coreutils,
  gawk,
  gnugrep,
  gnused,
  iproute2,
  shadow,
  systemd,
}:

# kiro-enable-ssh with its short name kes, as on Arch
let
  script = writeShellApplication {
    name = "kiro-enable-ssh";
    runtimeInputs = [
      coreutils
      gawk
      gnugrep
      gnused
      iproute2
      shadow
      systemd
    ];
    text = builtins.readFile ./kiro-enable-ssh.sh;
  };
in
symlinkJoin {
  name = "kiro-enable-ssh";
  paths = [
    script
    (runCommand "kes" { } ''
      mkdir -p $out/bin
      ln -s ${script}/bin/kiro-enable-ssh $out/bin/kes
    '')
  ];
}
