let
  palette = {
    red_bright = "#d40000";
    red_deep = "#850505";
    red_glow = "#ff3b47";
    black_soft = "#221b1d";
    black_mid = "#161213";
    black_matte = "#0d0b0c";
    white = "#f0eded";
    ink = "#09090b";
  };
in {
  programs.wofi = {
    enable = true;
    style = ''
      /* --- Master Container Window --- */
      window {
          margin: 0px;
          background-color: ${palette.black_matte};
          color: ${palette.white};
          font-family: "JetBrainsMono Nerd Font", "FiraCode Nerd Font", monospace;
          font-size: 13px;
          font-weight: bold;
          border: 1px solid ${palette.black_soft};
          border-radius: 6px;
      }

      /* --- Search Bar Container --- */
      #outer-box {
          margin: 10px;
          background-color: transparent;
      }

      /* --- Search Input Box --- */
      #input {
          margin-bottom: 10px;
          border: 1px solid ${palette.black_soft};
          border-radius: 6px;
          padding: 6px 12px;
          background-color: ${palette.black_mid};
          color: ${palette.white};
      }

      /* --- Search Input when Focused --- */
      #input:focus {
          border: 1px solid ${palette.red_bright};
          box-shadow: none;
          outline: none;
      }

      /* --- App List Container --- */
      #scroll {
          margin: 0px;
          background-color: transparent;
      }

      #text {
          margin: 0px;
          background-color: transparent;
          color: ${palette.white};
      }

      /* --- Unselected List Items --- */
      #entry {
          padding: 8px 12px;
          background-color: transparent;
          border: 1px solid transparent;
          border-radius: 4px;
      }

      /* --- Active/Selected Item (Matching MangoWM active tag layout) --- */
      #entry:selected {
          background-color: ${palette.red_deep};
          border: 1px solid ${palette.red_bright};
          border-radius: 4px;
      }

      /* Keep text crisp off-white on deep crimson selection */
      #entry:selected #text {
          color: ${palette.white};
          background-color: transparent;
      }

      /* Ensure image/icon background goes transparent when selected */
      #entry:selected #img {
          background-color: transparent;
      }
    '';
    settings = {
      width = 400;
      height = 350;
      location = "center";
      show = "drun";
      prompt = "Search Apps...";
      filter_rate = 100;
      allow_markup = true;
      no_actions = true;
      halign = "fill";
      orientation = "vertical";
      insensitive = true;
      term = "ghostty";
    };
  };
}
