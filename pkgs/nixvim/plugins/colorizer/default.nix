{ ... }:
{
  plugins.colorizer.settings = {
    options = {
      parsers = {
        css = true;
        css_fn = true;
        rgb.enable = true;
        names.enable = true;
        hex.enable = true;
      };

      display = {
        mode = "background";
        virtualtext.position = "after";
      };
    };

    filetypes = {
      __unkeyed-1 = "*";
      __unkeyed-2 = "!vim";
    };
  };
}
