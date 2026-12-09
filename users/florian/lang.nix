{rootPath, ...}: {
  # Personal additions to packages/lang/default.nix, which imports this
  imports = [
    (rootPath + "/packages/lang/rust.nix") # cargo workflow tools, rust-analyzer config
    (rootPath + "/packages/lang/cpp.nix") # clangd, cmake, static analysis
    (rootPath + "/packages/lang/js.nix") # node, bun (slidev needs bun)
  ];
}
