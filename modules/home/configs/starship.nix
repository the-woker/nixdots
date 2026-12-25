{lib, ...}: {
  programs.starship = {
    enable = true;
    enableZshIntegration = true;

    settings = {
      "$schema" = "https://starship.rs/config-schema.json";

      palette = "crimson_obsidian";

      format = lib.concatStrings [
        "\n"
        "[░▒▓](red_bright)"
        "$os"
        "$hostname"
        "[](bg:red_deep fg:red_bright)"
        "$directory"
        "[](fg:red_deep bg:black_soft)"
        "$git_branch"
        "$git_status"
        "$jj_bookmark"
        "$jj_status"
        "[](fg:black_soft bg:black_mid)"
        "$nodejs"
        "$bun"
        "$rust"
        "$golang"
        "$php"
        "[](fg:black_mid bg:black_matte)"
        "$time"
        "[ ](fg:black_matte)"
        "$character"
      ];

      palettes.crimson_obsidian = {
        red_bright = "#d40000";
        red_deep = "#850505";
        red_glow = "#ff3b47";
        black_soft = "#221b1d";
        black_mid = "#161213";
        black_matte = "#0d0b0c";
        white = "#f0eded";
        ink = "#09090b";
      };

      os = {
        style = "bg:red_bright fg:ink";
        format = "[ $symbol ]($style)";
        disabled = false;
        symbols = {
          NixOS = " ";
        };
      };

      hostname = {
        ssh_only = false; # Change to false if you want it visible on your local machine too
        style = "bg:red_bright fg:ink bold";
        format = "[$hostname ]($style)";
      };

      directory = {
        style = "fg:white bg:red_deep";
        format = "[ $path ]($style)";
        truncation_length = 3;
        truncation_symbol = "…/";
        substitutions = {
          Downloads = " ";
          Music = " ";
          Pictures = " ";
        };
      };

      git_branch = {
        symbol = "";
        style = "bg:black_soft";
        format = "[[ $symbol $branch ](fg:red_glow bg:black_soft)]($style)";
      };

      git_status = {
        style = "bg:black_soft";
        format = "[[($all_status$ahead_behind )](fg:red_glow bg:black_soft)]($style)";
      };

      jj_bookmark = {
        symbol = "";
        style = "bg:black_soft";
        format = "[[ $symbol $bookmark(@$remote)$diverged( \\(+$overflow_count others\\)) ](fg:red_glow bg:black_soft)]($style)";
      };

      jj_status = {
        style = "bg:black_soft";
        format = "[[($all )](fg:red_glow bg:black_soft)]($style)";
      };

      nodejs = {
        symbol = "";
        style = "bg:black_mid";
        format = "[[ $symbol ($version) ](fg:red_glow bg:black_mid)]($style)";
      };

      bun = {
        symbol = "";
        style = "bg:black_mid";
        format = "[[ $symbol ($version) ](fg:red_glow bg:black_mid)]($style)";
      };

      rust = {
        symbol = "";
        style = "bg:black_mid";
        format = "[[ $symbol ($version) ](fg:red_glow bg:black_mid)]($style)";
      };

      golang = {
        symbol = "";
        style = "bg:black_mid";
        format = "[[ $symbol ($version) ](fg:red_glow bg:black_mid)]($style)";
      };

      php = {
        symbol = "";
        style = "bg:black_mid";
        format = "[[ $symbol ($version) ](fg:red_glow bg:black_mid)]($style)";
      };

      time = {
        disabled = false;
        time_format = "%R";
        style = "bg:black_matte";
        format = "[[  $time ](fg:red_bright bg:black_matte)]($style)";
      };

      character = {
        success_symbol = "[❯](bold red_glow)";
        error_symbol = "[❯](bold red_bright)";
        vimcmd_symbol = "[❮](bold white)";
      };
    };
  };
}
