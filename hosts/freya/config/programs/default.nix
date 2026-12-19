{ self', ... }: {
  programs = {
    vim = {
      package = self'.packages.vim;
      defaultEditor = true;
    };
  };
}
