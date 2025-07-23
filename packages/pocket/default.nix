{ lib
, buildGoModule
, fetchFromGitHub
, installShellFiles
}:

buildGoModule rec {
  pname = "pocket";
  version = "1.0.0";

  src = fetchFromGitHub {
    owner = "agentstation";
    repo = "pocket";
    rev = "v${version}";
    # TODO: Replace with actual hash when v1.0.0 is released
    # To get the hash: nix-prefetch-url --unpack https://github.com/agentstation/pocket/archive/refs/tags/v1.0.0.tar.gz
    hash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
  };

  # TODO: Replace with actual vendorHash when v1.0.0 is released
  # To get the hash: Set to lib.fakeHash and run nix build, then use the hash from the error
  vendorHash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${version}"
  ];

  subPackages = [ "cmd/pocket" ];

  nativeBuildInputs = [ installShellFiles ];

  postInstall = ''
    # Install shell completions if they exist
    if [ -f completions/pocket.bash ]; then
      installShellCompletion --bash completions/pocket.bash
    fi
    if [ -f completions/_pocket ]; then
      installShellCompletion --zsh completions/_pocket
    fi
    if [ -f completions/pocket.fish ]; then
      installShellCompletion --fish completions/pocket.fish
    fi

    # Install documentation
    mkdir -p $out/share/doc/pocket
    cp -r README.md LICENSE $out/share/doc/pocket/ || true
    
    # Install examples if they exist
    if [ -d examples/cli ]; then
      mkdir -p $out/share/pocket
      cp -r examples/cli $out/share/pocket/examples
    fi
  '';

  meta = with lib; {
    description = "Graph execution engine for LLM workflows - CLI tool for executing workflows defined as graphs";
    homepage = "https://github.com/agentstation/pocket";
    license = licenses.mit;
    maintainers = with maintainers; [ ];
    mainProgram = "pocket";
  };
}