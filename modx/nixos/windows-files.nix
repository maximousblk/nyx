{
  config,
  lib,
  pkgs,
  ...
}:
let
  # WSL's /init runs as wslpath under that name, and wslpath fails for unmounted drives,
  # so an unmounted drive fails activation instead of writing to the Linux disk.
  # https://github.com/microsoft/WSL/blob/fb8844bccaba73cf7c2f94c86c0186cee5fdb5e1/src/linux/init/init.cpp#L188-L200
  exports = lib.mapAttrsToList (path: file: ''
    (
      set -e
      destination=$(exec -a wslpath /init -u ${lib.escapeShellArg path})
      ${pkgs.coreutils}/bin/install -Dm644 ${lib.escapeShellArg "${file.source}"} "$destination"
      echo "Installed Windows file: ${path}"
    )
  '') config.windowsFiles;
in
{
  options.windowsFiles = lib.mkOption {
    type = lib.types.attrsOf (
      lib.types.submodule {
        options.source = lib.mkOption {
          type = lib.types.path;
          description = "File to copy to this Windows path.";
        };
      }
    );
    default = { };
    example = lib.literalExpression ''{ "C:/Users/alice/.wslconfig".source = ./wslconfig; }'';
    description = ''
      Files copied to Windows drives during activation, keyed by Windows path.
      Activation fails without writing a file when its drive is not mounted.
    '';
  };

  config = lib.mkIf (config.windowsFiles != { }) { system.activationScripts.windowsFiles = lib.concatStringsSep "\n" exports; };
}
