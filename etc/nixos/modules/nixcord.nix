{ ... }:

{
  programs.nixcord = {
    enable = true;
    user = "aether";
    discord.enable = false;
    vesktop.enable = false;

    discord.phoenix = {
      enable = true;
      sunbird.enable = true;
    };
  };
}
