{ ... }:
{
  plugins.cloak.settings = {
    cloak_character = "*";
    highlight_group = "Comment";
    patterns = [
      {
        cloak_pattern = [
          "=.+"
          "pass.+"
          ":.+"
          "-.+"
        ];
        file_pattern = [
          ".env*"
          "wrangler.toml"
          ".dev.vars"
          "*.crypt.nix"
          "*secrets*.yaml"
          "*secrets*.yml"
        ];
      }
    ];
  };

  keymaps = [
    {
      action = "<CMD>CloakDisable<CR>";
      key = "<leader>Cd";
      options = {
        silent = true;
        desc = "(C)loak (d)isable";
      };
    }
    {
      action = "<CMD>CloakEnable<CR>";
      key = "<leader>Ce";
      options = {
        silent = true;
        desc = "(C)loak (e)nable";
      };
    }
    {
      action = "<CMD>CloakPreviewLine<CR>";
      key = "<leader>Cp";
      options = {
        silent = true;
        desc = "(C)loak (p)review line";
      };
    }
    {
      action = "<CMD>CloakToggle<CR>";
      key = "<leader>Ct";
      options = {
        silent = true;
        desc = "(C)loak (t)oggle";
      };
    }
  ];
}
