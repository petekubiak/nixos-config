{ config, ... }: {
  programs.jujutsu = {
    enable = true;

    settings = {
      user = config.programs.git.settings.user;
      ui.editor = "hx";

      fix.tools.clang-format = {
        command = [
          "clang-format"
          "--assume-filename=$path"
        ];
        patterns = [ "glob:'**/*.{c,cpp,h}'" ];
      };
    };
  };
}
