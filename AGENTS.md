# Working on PeerUnlock binary distribution

Use the published release and raw module source selected by `release.nix` and `flake.nix`. Keep the distribution limited to packages and the NixOS adapter. Preserve the executable and notice bytes, the independent client/daemon derivations, explicit package overrides and upstream platform limits. Keep release checks and their dependencies outside consumer derivations.

Read the qualification and publication procedure before changing release metadata. Agents can run the installer and independent contents verifier directly on reviewed archives. Run `git diff --check` before handoff. The maintainer generates and inspects `flake.lock` and runs Nix and native system qualification outside the agent jail. [Contribution guide](CONTRIBUTING.md)

Register newly created project files with `git add --intent-to-add -- <paths>`. Leave staging contents, commits, tags, remote repository creation and publication to the maintainer. Exclude private identities, host details and generated outputs from review materials.
