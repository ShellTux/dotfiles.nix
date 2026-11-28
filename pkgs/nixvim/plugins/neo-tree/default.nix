{ ... }:
let
  position = "float";
in
{
  plugins.neo-tree.settings = {
    close_if_last_window = true;
    filesystem = {
      follow_current_file = {
        enabled = true;
        leave_dirs_open = true;
      };
    };
    window = {
      width = 40;
      height = 12;
    };
  };

  keymaps = [
    {
      action = "<CMD>Neotree position=${position} toggle<CR>";
      key = "<leader>e";
      options = {
        silent = true;
        desc = "Open Neotree";
      };
    }
    {
      action = "<CMD>Neotree position=${position} toggle<CR>";
      key = "<leader>Nt";
      options = {
        silent = true;
        desc = "Open (N)eo(t)ree";
      };
    }
    {
      action = "<CMD>Neotree position=${position} source=buffers<CR>";
      key = "<leader>Nb";
      options = {
        silent = true;
        desc = "Open (N)eoTree (b)uffers";
      };
    }
    {
      action = "<CMD>Neotree position=${position} source=git_status<CR>";
      key = "<leader>Ng";
      options = {
        silent = true;
        desc = "Open (N)eoTree (g)it status";
      };
    }
  ];
}
