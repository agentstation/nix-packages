{ lib
, stdenv
, fetchFromGitHub
, makeWrapper
, installShellFiles
, dnsutils
}:

stdenv.mkDerivation rec {
  pname = "tydirium";
  version = "1.4.1";

  src = fetchFromGitHub {
    owner = "agentstation";
    repo = "tydirium";
    rev = "v${version}";
    hash = "sha256-1e9jCX/tC4L5wzGyPqEo/Y9r3Qendhll2YhQW4d9R68=";
  };

  nativeBuildInputs = [ makeWrapper installShellFiles ];

  # Runtime dependency on dig
  buildInputs = [ dnsutils ];

  installPhase = ''
    runHook preInstall

    # Install the main script
    install -Dm755 tydirium $out/bin/tydirium

    # Wrap the script to ensure dig is in PATH
    wrapProgram $out/bin/tydirium \
      --prefix PATH : ${lib.makeBinPath [ dnsutils ]}

    # Install shell completions
    if [ -f completions/tydirium.bash ]; then
      installShellCompletion --bash completions/tydirium.bash
    fi
    if [ -f completions/_tydirium ]; then
      installShellCompletion --zsh completions/_tydirium
    fi
    if [ -f completions/tydirium.fish ]; then
      installShellCompletion --fish completions/tydirium.fish
    fi

    # Install man page
    if [ -f man/tydirium.1 ]; then
      installManPage man/tydirium.1
    fi

    # Install documentation
    mkdir -p $out/share/doc/tydirium
    cp -v README.md LICENSE CHANGELOG.md $out/share/doc/tydirium/ || true

    # Install examples if available
    if [ -d examples ]; then
      mkdir -p $out/share/tydirium
      cp -r examples $out/share/tydirium/
    fi

    runHook postInstall
  '';

  meta = with lib; {
    description = "Email authentication checker - It's an older email, sir, but it checks out";
    homepage = "https://github.com/agentstation/tydirium";
    license = licenses.mit;
    maintainers = with maintainers; [ ];
    mainProgram = "tydirium";
    platforms = platforms.unix;
  };
}