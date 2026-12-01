{
  imports = [
    ../../modules/path.nix
    # Sunshine は laptop だけ (sunshine-toggle で必要な時だけ起動する)
    ../../modules/sunshine.nix
  ];
}
