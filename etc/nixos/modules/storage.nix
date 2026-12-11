{
  environment.etc."crypttab".text = ''
    games UUID=7568173e-b0c0-4212-ae1a-8f706c80fd0e /root/.keys/games.bitlk bitlk,nofail,headless
  '';

  fileSystems."/mnt/games" = {
    device = "/dev/mapper/games";
    fsType = "ntfs3";
    noCheck = true;
    options = [
      "rw"
      "nofail"
      "uid=1000"
      "gid=100"
      "umask=0022"
      "windows_names"
      "x-systemd.device-timeout=15s"
    ];
  };
}
