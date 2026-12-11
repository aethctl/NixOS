{ config, lib, pkgs, ... }:

let
  cfg = config.programs.nixcord;
  manifest = builtins.fromJSON (builtins.readFile ./manifest.json);
  enabledPlugins = [
    "always-expand-roles"
    "bigger-stream-preview"
    "call-timer"
    "clear-urls"
    "collapse-channels"
    "desktop-themes"
    "disable-call-idle"
    "favorite-anything"
    "fix-embeds"
    "font-changer"
    "game-activity-toggle"
    "gif-names"
    "gif-paste"
    "gif-provider-switcher"
    "member-count"
    "message-latency"
    "message-logger"
    "more-quick-reactions"
    "new-guild-settings"
    "no-ads"
    "no-blocked-messages"
    "no-f1"
    "no-pending-count"
    "no-telemetry"
    "permissions-viewer"
    "platform-indicators"
    "relationship-notifier"
    "reverse-image-search"
    "scroll-speed-fix"
    "send-and-forget"
    "send-timestamps"
    "server-list-indicators"
    "session-notifier"
    "show-me-your-name"
    "show-timeout-duration"
    "silent-message-toggle"
    "silent-typing"
    "unsuppress-embeds"
    "valid-user"
    "view-icons"
    "view-raw"
    "voice-indicator"
  ];

  optionalPlugins = [
    "anonymise-file-names"
    "block-keywords"
    "blur-nsfw"
    "ctrl-enter-send"
    "dearrow"
    "global-badges"
    "hide-composer-buttons"
    "keyword-notify"
    "native-titlebar"
    "no-accidental-calls"
    "no-animations"
    "no-profile-themes"
    "no-reply-mention"
    "notification-volume"
    "questify"
    "quick-delete"
    "read-all"
    "reviewdb"
    "spoiler-mode"
    "taptap"
    "text-replace"
    "translate"
  ];

  plugins = enabledPlugins ++ optionalPlugins;

  settings = { };

  selected = builtins.listToAttrs (map (name: {
    inherit name;
    value = {
      hash = manifest.plugins.${name};
      format = manifest.formats.${name};
    };
  }) plugins);
  verified = lib.all (name:
    builtins.hashFile "sha256" (./bundles + "/${name}.${selected.${name}.format}") == selected.${name}.hash
  ) plugins;
  policy = pkgs.writeText "sunbird-plugin-policy.json" (builtins.toJSON {
    inherit settings;
    enabled = enabledPlugins;
    plugins = selected;
  });
  sync = pkgs.writeShellApplication {
    name = "sunbird-sync-plugins";
    runtimeInputs = [ pkgs.python3 ];
    text = ''
      exec python3 ${./sync.py} ${policy} ${./bundles} "$HOME/.local/share/discord-phoenix/sunbird"
    '';
  };
in {
  assertions = [{
    assertion = cfg.enable && cfg.discord.phoenix.enable && cfg.discord.phoenix.sunbird.enable && verified;
    message = "Sunbird declarative plugins require Phoenix, Sunbird and verified WASM bundles.";
  }];

  environment.systemPackages = [ sync ];

  system.activationScripts.sunbirdPlugins = {
    deps = [ "users" ];
    supportsDryActivation = false;
    text = ''
      runuser --user ${lib.escapeShellArg cfg.user} -- ${lib.getExe sync}
    '';
  };
}
