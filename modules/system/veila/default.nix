{
  inputs,
  settings,
  ...
}: {
  imports = [inputs.veila.nixosModules.default];

  programs.veila = {
    enable = true;
    service.enable = false;

    settings = {
      visuals = {
        clock = {
          format = "24h";
          meridiem_font_size = 22;
          meridiem_x = 6;
          meridiem_y = 7;
          font_family = "Geom";
          font_weight = 600;
          color = "#585858";
          font_size = 88;
          halign = "center";
          valign = "top";
          x = 0;
          y = 40;
        };
        date = {
          format = "long";
          font_family = "Geom";
          font_weight = 600;
          font_size = 18;
          color = "#585858";
          halign = "center";
          valign = "top";
          x = 0;
          y = 140;
        };
        input = {
          placeholder = "Password";
          background_color = "#585858";
          width = 310;
          height = 54;
          radius = 10;
          mask_color = "#ffffff";
          font_family = "Google Sans Flex";
          font_weight = 400;
          font_size = 16;
          halign = "center";
          valign = "center";
          x = 0;
          y = 80;
        };
        status = {
          mode = "inline";
          rejected_color = "rgba(255, 213, 213, 0.98)";
          pending_color = "rgba(236, 236, 236, 0.88)";
        };
        eye.color = "#585858";
        caps_lock.color = "#585858";
        placeholder.color = "#585858";
        avatar = {
          image_path = "/home/${settings.name}/nixdots/modules/system/veila/logo.jpg";
          size = 150;
          background_color = "#585858";
          placeholder_padding = 28;
          halign = "center";
          valign = "center";
          x = 0;
          y = -120;
        };
        username = {
          enabled = true;
          font_family = "Google Sans Flex";
          font_weight = 400;
          color = "#585858";
          font_size = 28;
          halign = "center";
          valign = "center";
          x = 0;
          y = 0;
        };
        keyboard.enabled = false;
      };
      background = {
        mode = "file";
        path = "/home/${settings.name}/nixdots/hosts/berserk.png";
      };
    };
  };
}
