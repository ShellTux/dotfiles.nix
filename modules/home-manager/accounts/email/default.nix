{ lib', ... }:
let
  inherit (lib'.flake) mkDefaultRecursive;
in
{
  config = mkDefaultRecursive {
    accounts.email = {
      maildirBasePath = "Mail";
    };
  };
}
