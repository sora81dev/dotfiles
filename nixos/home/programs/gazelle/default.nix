{ pkgs, inputs, ... }:
{
  # The gazelle home module only writes config.json; it does not install the package.
  home.packages = [
    inputs.gazelle.packages.${pkgs.system}.default
  ];

  programs.gazelle = {
    enable = true;
    settings = {
      theme = "solarized-light";
    };
  };
}
