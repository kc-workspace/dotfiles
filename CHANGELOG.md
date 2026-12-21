# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Calendar Versioning](https://calver.org) (`YYYY.M.MICRO`).

## [2026.12.2](https://github.com/kc-workspace/dotfiles/compare/v2026.12.1...v2026.12.2) - 2026-12-21

## [2026.12.1](https://github.com/kc-workspace/dotfiles/compare/v2026.12.0...v2026.12.1) - 2026-12-14

### Added

- **chezmoi:** Exclude scripts from diff and status output by @kamontat ([ded921a](https://github.com/kc-workspace/dotfiles/commit/ded921a2c6de214a928819731725b200d6a4802a))

### New Contributors
* @github-actions[bot] made their first contribution
## [2026.12.0](https://github.com/kc-workspace/dotfiles/compare/v1.0.0...v2026.12.0) - 2026-12-07

### Added

- **release:** Switch to calendar versioning with weekly docker release by @kamontat in [#73](https://github.com/kc-workspace/dotfiles/pull/73)
- **deps:** Install packages based on feature flags by @kamontat in [#72](https://github.com/kc-workspace/dotfiles/pull/72)
- **deps:** Install ripgrep via brew (apk on alpine) by @kamontat ([81465c1](https://github.com/kc-workspace/dotfiles/commit/81465c1adf0074a166f5624dbcb2ae878bb2725b))

### Changed

- **codex:** Add tui config for codex cli by @kamontat ([dd38c8f](https://github.com/kc-workspace/dotfiles/commit/dd38c8f1f078c7251908f292e59aed33d44cfcd6))
- **zsh:** Drop zinit ripgrep plugin by @kamontat ([41c8ffb](https://github.com/kc-workspace/dotfiles/commit/41c8ffb81f92de8207f9fa70b26072cb41c80452))
- **claude:** Disable claude code auto-updater by @kamontat ([938f169](https://github.com/kc-workspace/dotfiles/commit/938f169de76d356d11dcb3adaaf9b25cccf816b3))
- **zsh:** Drop neovim install method and only set editor env and alias by @kamontat ([abb4ac6](https://github.com/kc-workspace/dotfiles/commit/abb4ac6bb2e4493312cdcc211539e1570d9b0525))

### Fixed

- **deps:** Skip brew script on alpine where homebrew is unsupported by @kamontat ([1cfad34](https://github.com/kc-workspace/dotfiles/commit/1cfad343e5f241a1c894fff48c11e70bf207556c))
- **scripts:** Resolve nvim from brew or PATH in nvim featureflag by @kamontat ([f23596a](https://github.com/kc-workspace/dotfiles/commit/f23596a8128a3948052226b2b961ffdb473e9c68))
- **deps:** Install neovim via brew (apk on alpine) instead of mise by @kamontat ([b7b30a3](https://github.com/kc-workspace/dotfiles/commit/b7b30a36191d88115299c6c3f63f130fa7dff9cd))

## [1.0.0](https://github.com/kc-workspace/dotfiles/compare/v0.9.0...v1.0.0) - 2026-12-02

### Added

- **deps:** Install gh on linux via brew (apk on alpine) by @kamontat ([33a604e](https://github.com/kc-workspace/dotfiles/commit/33a604e31c70864ced89502533775505bfc3e637))
- **shell:** Add new `czp` for chezmoi push command on v2.73 by @kamontat ([2db5c59](https://github.com/kc-workspace/dotfiles/commit/2db5c59b1957ec53e35fa8ff82cd5813ceea498d))

### Changed

- **zsh:** Check before adding PATH and fpath entries instead of typeset -U by @kamontat ([83007f0](https://github.com/kc-workspace/dotfiles/commit/83007f0c19f90268ee240fbc9c04b794e9f194dc))
- **docker:** Shrink image by ignoring non-dotfile files and cleaning package cache in same layer by @kamontat ([cd51021](https://github.com/kc-workspace/dotfiles/commit/cd51021faaeb7a4d1e3853676b7cb621e116f35e))
- **git:** Use gh directly as credential helper instead of mise x github-cli@latest by @kamontat ([83b3269](https://github.com/kc-workspace/dotfiles/commit/83b32690de4da8a6d499cbb0fbe7bb2e51d536ff))
- **codex:** Upgrade codex app to v26.1123.92249 by @kamontat ([172f02b](https://github.com/kc-workspace/dotfiles/commit/172f02b1f7db6822933f07666a64a26b0c04c2fb))
- **deps:** Move 1password-cli and gh from mise to brew casks by @kamontat ([595bef2](https://github.com/kc-workspace/dotfiles/commit/595bef2438866ff22e615e4cac4d5ec67fdca6d5))
- Sync target and source directories by @kamontat ([faa811f](https://github.com/kc-workspace/dotfiles/commit/faa811fec22e65f271d5d410a1ae50c01f605614))
- **mise:** Remove codex alias since mise have it builtin by @kamontat ([c350420](https://github.com/kc-workspace/dotfiles/commit/c350420920399df14f5d30f198749c530eafdbc6))
- **deps:** Upgrade chezmoi from v2.73 to v2.74 by @kamontat ([c2b7f04](https://github.com/kc-workspace/dotfiles/commit/c2b7f04279b8d03a6af84600e3649282b778faa4))
- **opencode:** Migrate opencode v1 to v2 by @kamontat ([b6154cb](https://github.com/kc-workspace/dotfiles/commit/b6154cbdf91939ab481e01a91a83e72fab94fb67))
- **aws-vpn:** Add new vpn config for us-east-2 by @kamontat ([112b488](https://github.com/kc-workspace/dotfiles/commit/112b488d1608c75d032bd34dc037609f02bb7dcf))
- Sync target and source directories by @kamontat ([0b478bf](https://github.com/kc-workspace/dotfiles/commit/0b478bfe821e3c981655b2b551bd314ccb1c17f7))
- **dep:** Upgrade couple of dependencies by @kamontat ([11b2b89](https://github.com/kc-workspace/dotfiles/commit/11b2b8978144c98ecc4fef85d13ddb01c008df14))
- **dep:** Upgrade uv from v0.10 to v0.13 by @kamontat ([60cb5b8](https://github.com/kc-workspace/dotfiles/commit/60cb5b81325a0d5a89782f3d3469e0b0e7ec2fd8))
- **dep:** Upgrade installed chezmoi from v2.70.5 to v2.73.3 by @kamontat ([5b0cd72](https://github.com/kc-workspace/dotfiles/commit/5b0cd72f76cc3bd88839b4c752493daa2f150466))
- **mise:** Move legacy cluster to *1, and default to new cluster instead by @kamontat ([166e49f](https://github.com/kc-workspace/dotfiles/commit/166e49f0f6dcfb37dd3d7a63708f7f8145714f7f))

### Fixed

- **mise:** Disable activate_shims by default by @kamontat ([3a5857b](https://github.com/kc-workspace/dotfiles/commit/3a5857bbfc1cada1d106f650c59a4c7fea0100d8))
- **kdf:** Wait for async treesitter install before quitting nvim by @kamontat ([bc46f6f](https://github.com/kc-workspace/dotfiles/commit/bc46f6fcf10eefca08c58228c8114167116612d9))
- **security:** Make ~/.ssh, ~/.aws and ssh config private (0700/0600) by @kamontat ([fdd8bce](https://github.com/kc-workspace/dotfiles/commit/fdd8bce80a79d1d7f7b014521b89faf899de1ef2))
- **scripts:** Re-run nvim and zinit setup on config change and surface nvim failures by @kamontat ([3b00c75](https://github.com/kc-workspace/dotfiles/commit/3b00c759f5c7c592cb45a7392deb91354472e658))
- **zsh:** Keep PATH and fpath unique across login and nested shells by @kamontat ([a710326](https://github.com/kc-workspace/dotfiles/commit/a710326b0e5e87ecfe6a53a47f457c672920fe6c))
- **chezmoi:** Remove debug dump of template context from generated config by @kamontat ([9e47452](https://github.com/kc-workspace/dotfiles/commit/9e4745290dd05864403bdebcb05810d6ff614a33))
- **defaults:** Ignore killall failure when target app is not running by @kamontat ([e00b819](https://github.com/kc-workspace/dotfiles/commit/e00b819dfbd94c74aa179092813ccc8b53b08d3e))
- **mise:** Re-run install when mise config changes and define mise_cmd when autoinstall is off by @kamontat ([9583fa6](https://github.com/kc-workspace/dotfiles/commit/9583fa6b024dca368f6ee97f72cba053c42e4886))
- **zsh:** Source fzf key bindings instead of saving them as completion file by @kamontat ([bba4e6f](https://github.com/kc-workspace/dotfiles/commit/bba4e6f4686ac2db38e09225f3bacaacbd01c7f5))
- **age:** Create key dir first, chmod decoded key, and really skip on GitHub Actions by @kamontat ([d52bb31](https://github.com/kc-workspace/dotfiles/commit/d52bb3142b4899829584088c087595e6849c044c))
- **brew:** Move gh from casks to packages since no gh cask exists by @kamontat ([bac1dde](https://github.com/kc-workspace/dotfiles/commit/bac1dde55e213fd854c45bdc0a3e98a657447784))
- **config:** Json format on codex by @kamontat ([abe76f3](https://github.com/kc-workspace/dotfiles/commit/abe76f3b3a7cc6ece443da0eecdf9ec4aa9ec59e))
- **zsh:** Imgcat is working on ghostty again by @kamontat ([c7cc871](https://github.com/kc-workspace/dotfiles/commit/c7cc871ee1f86c890a2546f128b4cd5fe9b61061))
- **ghostty:** New ghostty v1.4 support macos 27 now; no workaround needed by @kamontat ([0227d65](https://github.com/kc-workspace/dotfiles/commit/0227d658bbf27ec5edf1fde5d796eecbab303287))

## [0.9.0](https://github.com/kc-workspace/dotfiles/compare/v0.8.0...v0.9.0) - 2026-10-19

### Added

- **claude:** Add statusline command by @kamontat ([c781a3f](https://github.com/kc-workspace/dotfiles/commit/c781a3f19b8fffab09b2cd63ce1a83f725662f51))
- **config:** Add forceDisabled option for featureFlags/helpers/include to force disable with reason why by @kamontat ([d25b6d5](https://github.com/kc-workspace/dotfiles/commit/d25b6d5c609a50e443cc87472b0a867db00ba20b))
- **codex:** Update desktop UI settings (STEPS_PROSE, font sizes, alignment) by @kamontat ([f7d2370](https://github.com/kc-workspace/dotfiles/commit/f7d23709c2f3de9fa5c35ad582225db500688624))
- **codex:** Enable pdf/template-creator plugins and js_repl feature by @kamontat ([1d23e58](https://github.com/kc-workspace/dotfiles/commit/1d23e58bf36ecbf189c9ea3bf213c3e4d218ff53))
- **macos:** Add 4-finger and 5-finger trackpad gestures by @kamontat ([c0c08ea](https://github.com/kc-workspace/dotfiles/commit/c0c08eae80596a6b6beebce6e4b5e2427d0eedb0))
- **macos:** Add two-finger trackpad gestures (smart zoom, notification center) by @kamontat ([d010ff1](https://github.com/kc-workspace/dotfiles/commit/d010ff1c1653985f290027c34f46e288dfae4c15))
- **macos:** Enable swipe navigation with scrolls and App Exposé gesture by @kamontat ([48eba77](https://github.com/kc-workspace/dotfiles/commit/48eba774135b2bef64af1ad33288572bdf76f181))

### Changed

- **mise:** Enable dotnet backend for install dotnet tools by @kamontat ([604be07](https://github.com/kc-workspace/dotfiles/commit/604be07351e5acedb6911bd5fbe45163a64779e8))
- **copilot:** Re-enable some plugins to matches with claude and chatgpt by @kamontat ([e6ddb08](https://github.com/kc-workspace/dotfiles/commit/e6ddb08ab9d7a2e79b63687daf752ac5b3fc5bbf))
- **chatgpt:** Update config.toml by @kamontat ([604646a](https://github.com/kc-workspace/dotfiles/commit/604646a60d391a64485f92f33d73fa2a23bb0177))
- **claude:** Update settings.json file by @kamontat ([2ae7d6e](https://github.com/kc-workspace/dotfiles/commit/2ae7d6e6f973b5defcc88decc6876acfa3fb0120))
- **deps:** Upgrade bun in Personal from v1.3.1 to v1.4.2 by @kamontat ([be58981](https://github.com/kc-workspace/dotfiles/commit/be58981aed5028b4bef4182c65afe38f8ce990e6))
- Remove .env load on root mise config by @kamontat ([7e83028](https://github.com/kc-workspace/dotfiles/commit/7e83028e5915acbe9b44d24d6b4055fff796730d))
- Remove serena, most harness support lsp server now by @kamontat ([bd71f7c](https://github.com/kc-workspace/dotfiles/commit/bd71f7cfbf50b0042e4c1c9f427f473d3c473449))
- Remove serena hook from copilot we no longer use it by @kamontat ([fc404a1](https://github.com/kc-workspace/dotfiles/commit/fc404a121227ca422d0e58e96a37d9b9c49a9f17))
- **codex:** Use gpt-5.6 instead by @kamontat ([5382676](https://github.com/kc-workspace/dotfiles/commit/5382676cf104ee35a9c9afd408cacb1e0d90d518))
- **mise:** Alias codex to npm:@openai/codex by @kamontat ([e4c4d16](https://github.com/kc-workspace/dotfiles/commit/e4c4d16c7434aeafd7eae40aca1ef0ac4f20b78d))
- **claude:** Use lsp instead of serena by @kamontat ([99c5de4](https://github.com/kc-workspace/dotfiles/commit/99c5de462321794ec0dbde525bcfb6b03bedbe1c))
- **copilot:** Update plugins and default lsp by @kamontat ([544fbd8](https://github.com/kc-workspace/dotfiles/commit/544fbd81d61922b24e1a6dd6664ff8aed7f78ed7))
- Disable click wallpater to show desktop by @kamontat ([9eca065](https://github.com/kc-workspace/dotfiles/commit/9eca06530573f9481cfc181b57d62d765d12e00b))
- **deps:** Upgrade system level usage from v3 to v5 by @kamontat ([22a6fb7](https://github.com/kc-workspace/dotfiles/commit/22a6fb7f8b17ca5fdb9d892c2c416319e7c6ba24))
- **config:** Use gpt-5.6-luna as default model on copilot cli instead by @kamontat ([e0a537b](https://github.com/kc-workspace/dotfiles/commit/e0a537b94a97c3e923c7b969e6385e04e54ee0aa))
- **aws:** Add bedrock accounts for poweruser and admin by @kamontat ([2445375](https://github.com/kc-workspace/dotfiles/commit/24453756e374d0bafc551c92cc71a28b748a70e3))

### Fixed

- **data:** Separate spaces didn't configure correctly, and add couple more safari configs by @kamontat ([d3d43fc](https://github.com/kc-workspace/dotfiles/commit/d3d43fc8085351412a7caf9b246b77848557c275))
- **darwin:** Disable grouping of windows by app in Mission Control by @kamontat ([f102554](https://github.com/kc-workspace/dotfiles/commit/f102554a85a775758367ce7c350c76c42f18c47b))
- **ghostty:** Current config have bug om macos 27 by @kamontat ([40fc4c4](https://github.com/kc-workspace/dotfiles/commit/40fc4c4bb621f3f3d8493134987edb9a5c12b505))
- **git:** Git clone http didn't work currently by @kamontat ([dfc1c42](https://github.com/kc-workspace/dotfiles/commit/dfc1c42e6b2c3ccdd529d882fec5292ddb1771eb))
- Remove bartender notch it seem to have performance issue by @kamontat ([29feee6](https://github.com/kc-workspace/dotfiles/commit/29feee6c68c1e03d02a21f300a1f0054656f51cc))
- **zsh:** Invalid git stash icon by @kamontat ([2e0cb0a](https://github.com/kc-workspace/dotfiles/commit/2e0cb0a70717cd2f762972f524fb7e91dace00c3))
- **ssh:** Public key got renamed by @kamontat ([4cd2fc1](https://github.com/kc-workspace/dotfiles/commit/4cd2fc11e61db76e0c272f9ad5ba11a76cd7c6e1))
- **codex:** Update node_repl paths for cua_node bundle by @kamontat ([40416d6](https://github.com/kc-workspace/dotfiles/commit/40416d69b930477456aca0f5463a15c4a038dd5c))
- **codex:** Add missing whitespace trim marker in darwin gate by @kamontat ([c23bdf3](https://github.com/kc-workspace/dotfiles/commit/c23bdf3551d07809a4cb8b319459403f66f88f7c))
- **codex:** Gate of darwin specific feature in codex config by @kamontat ([e349c8b](https://github.com/kc-workspace/dotfiles/commit/e349c8bd21db73d67fea811ec1b6ebb8addd08e4))

## [0.8.0](https://github.com/kc-workspace/dotfiles/compare/v0.7.0...v0.8.0) - 2026-07-08

### Added

- **machine.darwin:** Add control center, hot corners, window manager, and spaces settings by @kamontat ([5570a2b](https://github.com/kc-workspace/dotfiles/commit/5570a2bb31f8177a39fbbca5d07c179ecc7bf432))
- **zsh:** Update aliases for lsd (l, la, and tree) by @kamontat ([c765253](https://github.com/kc-workspace/dotfiles/commit/c7652530a10be28ab1e6f350be6bc510d79a15dd))
- **copilot:** Add support for Copilot feature flags and hooks by @kamontat ([0cc6edf](https://github.com/kc-workspace/dotfiles/commit/0cc6edf2f5601097730b3cab636a20a62fccf512))
- **featureflags:** Add nvim and zinit install hooks by @kamontat ([e50a7c6](https://github.com/kc-workspace/dotfiles/commit/e50a7c691b244505be35fc5b742970ccb3da3264))
- **codex:** Add codex feature flag for config and hooks by @kamontat ([39bbe11](https://github.com/kc-workspace/dotfiles/commit/39bbe11746db2444f572e660bf2beb1e03c60b2d))
- **kdf-verify:** Modularize verification helpers and expand checks by @kamontat ([fdfbffb](https://github.com/kc-workspace/dotfiles/commit/fdfbffba1b419b04b3ffe50181ee987b138c7930))
- **script:** Add missing zinit source to kdf-utils by @kamontat ([b26a0ea](https://github.com/kc-workspace/dotfiles/commit/b26a0ea17d1312b9a15c247d45626592e692f6fc))
- **kdf:** Split setup into full and lite workflows by @kamontat ([deab536](https://github.com/kc-workspace/dotfiles/commit/deab536003ffe401c0e589c9e7ae6eadf5e46359))
- **ai:** Add gemini feature flag integration by @kamontat ([c2d900e](https://github.com/kc-workspace/dotfiles/commit/c2d900ea213948dcf7426c826d8e0c821fbf0f4c))
- **kdf:** Support configurable chezmoi runs by @kamontat ([72a7983](https://github.com/kc-workspace/dotfiles/commit/72a7983e0a0640655f8537bf203c2987f9e0492d))
- **skills:** Add feature-flag-integration workflow by @kamontat ([feb6153](https://github.com/kc-workspace/dotfiles/commit/feb61530742141814061b049aa2d070e1fc62143))
- **feature-flags:** Add ai::claude:enable by @kamontat ([430545f](https://github.com/kc-workspace/dotfiles/commit/430545f530a3196e4aaf7929131673bd0c2df859))
- **script:** First draft of kdf-setup.sh script by @kamontat ([6c08103](https://github.com/kc-workspace/dotfiles/commit/6c081036ea64ea049c2eb596cb9f31d4dea88725))
- Implement kdf-verify.sh script by @kamontat ([1e476b0](https://github.com/kc-workspace/dotfiles/commit/1e476b01b3e11a84d5229760965027a1af3e358c))
- Sync mise config from dest directory by @kamontat ([fa02556](https://github.com/kc-workspace/dotfiles/commit/fa025562f90f245752cc0cb6f8890388368a3961))
- **featureFlag:** Add 2 more flags: kube::personal:config and kube::stm:config by @kamontat ([c63a531](https://github.com/kc-workspace/dotfiles/commit/c63a53132adad698fe999441556f07ee45f8759b))
- **featureFlag:** Add git::personal:config, and git::stm:config template for personal and works config by @kamontat ([845f9b5](https://github.com/kc-workspace/dotfiles/commit/845f9b564a7e2165539bac3507f8f96ede12d91b))
- **featureFlag:** Add new homepi flags by @kamontat ([7179ab8](https://github.com/kc-workspace/dotfiles/commit/7179ab89ec68256c4fd5f5fcd37e85779ed89bc8))
- **featureFlag:** Add flag for github ssh and git signing key by @kamontat ([028c529](https://github.com/kc-workspace/dotfiles/commit/028c5297240ca245a8bfa5565e3f64c10fafdfa5))
- Move featureFlag content from template to .content directory by @kamontat ([749ef85](https://github.com/kc-workspace/dotfiles/commit/749ef85c003db28a542cfcd0e15828e211f7900f))
- **featureFlag:** Add support for ssh::onepassword:config flag by @kamontat ([7142977](https://github.com/kc-workspace/dotfiles/commit/714297740d19d82929b19c2fe748cf613efb323d))
- **featureFlag:** Add 4 new flags for ssh:: by @kamontat ([303c3bd](https://github.com/kc-workspace/dotfiles/commit/303c3bdd4b1b94c89c34cdf8194b845b776d7518))
- **featureFlags:** Add aws-vpn::stm:config flag for aws-client-vpn config by @kamontat ([793da2d](https://github.com/kc-workspace/dotfiles/commit/793da2daa70d9d64c3f47a466093d60d2265b6dc))
- **template:** Add format helper for output formatting in feature flags by @kamontat ([7d1f0be](https://github.com/kc-workspace/dotfiles/commit/7d1f0be36ee59b8e8d523293b37564133202c671))
- Implement 3 new featureFlags on git:: by @kamontat ([4b9fb41](https://github.com/kc-workspace/dotfiles/commit/4b9fb41c0be28c1353a200abc79cdf0647cc4d31))
- **template:** Add includeOnly helper for flag evaluation by @kamontat ([1d87672](https://github.com/kc-workspace/dotfiles/commit/1d876725b6379c916651a60a5cdd848c8c0cc8bc))
- Support disable age decrypt and/or 1pass fetch by @kamontat ([9a7fbe1](https://github.com/kc-workspace/dotfiles/commit/9a7fbe10a6b2232ea09cf95aa31894092f5da199))
- **warp:** Drive workspace aliases from feature flags by @kamontat ([9e7fccc](https://github.com/kc-workspace/dotfiles/commit/9e7fccc65daf75691c04e6c3ee7ba6458d483c90))
- **feature-flags:** Add mode-aware include rendering by @kamontat ([f6c7af2](https://github.com/kc-workspace/dotfiles/commit/f6c7af2cbafe9f1818913ed224f7b90de1a7d6a4))
- **template:** Global/helpers/getData now support overrides (not merge) by _overrides field by @kamontat ([8c668fd](https://github.com/kc-workspace/dotfiles/commit/8c668fdb1880909598fb0dae5b38185a6c99da70))
- **template:** Add helper function for featureFlag render by @kamontat ([b45d5f6](https://github.com/kc-workspace/dotfiles/commit/b45d5f6af4cbb1505bc3010706e9113ec0770f1f))
- Support new age with post-quantum mode by @kamontat ([944476c](https://github.com/kc-workspace/dotfiles/commit/944476c22847e6e80e7739005c8df4e1beb53a4c))
- **data:** Support featureFlags setting and definition how to get featureFlag content by @kamontat ([1bbe5a7](https://github.com/kc-workspace/dotfiles/commit/1bbe5a719a66f293ac57afd2ffdb71ae7e7cf0ce))
- **chezmoidata:** Migrate docker deps schema by @kamontat ([7d75005](https://github.com/kc-workspace/dotfiles/commit/7d75005eb582b36f43c3abde9bf6f1e0632753d0))
- **chezmoidata:** Migrate actions ubuntu deps schema by @kamontat ([0c833ed](https://github.com/kc-workspace/dotfiles/commit/0c833ed6adfd6e70bb4e45da336373a5fa234e2e))
- **script:** Support dependencies.dockutil command by @kamontat ([0dc1808](https://github.com/kc-workspace/dotfiles/commit/0dc1808dbdb13e61c73ab1a1cb8eca38a6d69576))
- **script:** Update scripts and editorconfig for newline handling by @kamontat ([76b5768](https://github.com/kc-workspace/dotfiles/commit/76b57680200e375dd519ed53fe88debdbeaa9045))
- **script:** Migrate mise set up script by @kamontat ([3aadaf7](https://github.com/kc-workspace/dotfiles/commit/3aadaf77420a5dceb70a81c15deff71769cde70b))
- **script:** Implement dependencies and remove empty script when no config by @kamontat ([4fd6253](https://github.com/kc-workspace/dotfiles/commit/4fd6253ab28d12ada35bb65e4ec8a6a002f97ccc))
- **chezmoi:** Implement mas dependency script by @kamontat ([e111d48](https://github.com/kc-workspace/dotfiles/commit/e111d48e7d1fe492895d964e20162c52dca9c129))
- Add decrypt private key script before everything by @kamontat ([05e34b8](https://github.com/kc-workspace/dotfiles/commit/05e34b87fd6d0ccc227f3291c78f590400cd80a1))
- **chezmoi:** Add dependency scripts for new schema by @kamontat ([7da34c3](https://github.com/kc-workspace/dotfiles/commit/7da34c30d6af190b5fe028cef80b987e58182b88))
- **template:** Add helper function to check if a value is empty by @kamontat ([73810a1](https://github.com/kc-workspace/dotfiles/commit/73810a140df6d214f422e9a1c21e9cc738a88d5b))
- **encryption:** Switch from GPG to AGE for encryption and add key file by @kamontat ([29200c0](https://github.com/kc-workspace/dotfiles/commit/29200c0339b8b18ce07015e2e198cfda0b754789))
- **chezmoi:** Implement preferences-defaults script for macOS by @kamontat ([d9e3d12](https://github.com/kc-workspace/dotfiles/commit/d9e3d120791261e91e041219ddf6929d79cb4ab6))
- **copilot:** Add footer display settings by @kamontat ([9a61cd4](https://github.com/kc-workspace/dotfiles/commit/9a61cd44f7febadd71e0c932f24ff2028b777971))
- **codex:** Add notchbar agent status hooks by @kamontat ([6f087cb](https://github.com/kc-workspace/dotfiles/commit/6f087cb2a3c6a22d793066f87487af5303c988ca))
- **mac:** Add trackpad by @kamontat ([0ae8887](https://github.com/kc-workspace/dotfiles/commit/0ae88876ea3d7ed41c286d2fdde0e8db1c7f8d26))
- **mac:** Add mouse and trackpad behavior by @kamontat ([1e12ad6](https://github.com/kc-workspace/dotfiles/commit/1e12ad606f14369978807c20469ece9e478edb40))
- **mac:** Config finder and prepare for mouse settings by @kamontat ([a3d5214](https://github.com/kc-workspace/dotfiles/commit/a3d5214f4ea91cf743fb35aa34e3ae0cf1db79d9))
- **script:** Improve script for macos settings by @kamontat ([2f16f85](https://github.com/kc-workspace/dotfiles/commit/2f16f857a2441b73aa4b80d5db94ea0b85b15fa4))
- **script:** Initiate shortkeyutil command for keyboard shortcut preference by @kamontat ([346ddb6](https://github.com/kc-workspace/dotfiles/commit/346ddb675700fd4d3c13d6695272dd62304b8354))
- **script:** Separate perferences to multiple files by @kamontat ([8d27e43](https://github.com/kc-workspace/dotfiles/commit/8d27e4393ca2ed7853105eedc4425244b60d7eef))
- **settings:** Allow git add/commit/push without prompt by @kamontat ([88fa11b](https://github.com/kc-workspace/dotfiles/commit/88fa11bbf00f26bdcf3143fef573ec300885865b))
- **settings:** Add playwright plugin to enabledPlugins by @kamontat ([8f28a5e](https://github.com/kc-workspace/dotfiles/commit/8f28a5e714e3fd7f9ae4bed0cdfda645eb2dc1bc))
- **config:** Move 1password ssh-agent config from gpg to template + 1password by @kamontat ([eab1038](https://github.com/kc-workspace/dotfiles/commit/eab103873520f2ae2d81faa35d18856126c3c529))
- **aws:** Move config to 1p instead of gpg by @kamontat ([65a700b](https://github.com/kc-workspace/dotfiles/commit/65a700b3ad95818f02617d62b8b60d0471f32590))
- **script:** Add scripts/cleanup.sh to delete chezmoi and developer tools by @kamontat ([a924cbf](https://github.com/kc-workspace/dotfiles/commit/a924cbfe829d4448fb0bb5af3355ac5e045ba32b))
- Add aws vpn config on machine profile by @kamontat ([f83cc75](https://github.com/kc-workspace/dotfiles/commit/f83cc75187146d32eb23dda4ed3efde227dd0892))
- **macos:** Support dockutil to align app in macos dock by @kamontat ([2df1247](https://github.com/kc-workspace/dotfiles/commit/2df1247ff6671d7479057d5f1f0a06c23ad2c857))
- **script:** Initiate set up macos perferences (global, dock for now) by @kamontat ([cf6d0d7](https://github.com/kc-workspace/dotfiles/commit/cf6d0d716d0a7f2ddbb34ba7b459ae510b663126))

### Changed

- **data:** Install brave origin as default browser instead by @kamontat ([8e4a24e](https://github.com/kc-workspace/dotfiles/commit/8e4a24e12e7a043d21d4cf9e398985aa745beab8))
- **mise:** Missing log only show on machine profile by @kamontat ([a35b39a](https://github.com/kc-workspace/dotfiles/commit/a35b39ad841d1d71dac3b47478d49f6e1e604da6))
- **docker:** Don't uninstall builds lib so what it make image a bit larger, but easier to use and debug by @kamontat ([cc06da7](https://github.com/kc-workspace/dotfiles/commit/cc06da7272171f931297fb6d3038d2eaa8417d66))
- **script:** Kdf-verify is back to check mise doctor and make actions to install all tools by default by @kamontat ([478fc55](https://github.com/kc-workspace/dotfiles/commit/478fc558c57bbcb6de5e0dc8003dbb965b9ed835))
- **script:** Mise doctor in kdf-verify.sh no longer require to pass by @kamontat ([a584618](https://github.com/kc-workspace/dotfiles/commit/a5846182c2fa907272d1f7c1d53c77f8b7d9b5c0))
- **script:** Op and gh is optional cli by @kamontat ([1c359ad](https://github.com/kc-workspace/dotfiles/commit/1c359ad8f10f3cda53fad5a30af704a4e19ef194))
- **setup:** Remove obsolete lite setup script by @kamontat ([87f7ead](https://github.com/kc-workspace/dotfiles/commit/87f7ead385e4afa3dc10fd95e40fb36f7ec02605))
- **scripts:** Standardize bash strict mode by @kamontat ([ce02ac5](https://github.com/kc-workspace/dotfiles/commit/ce02ac5901b77c3bd995864ea0133db0fdbd8fcc))
- **docker:** Add unoffical-builds for alpine docker by @kamontat ([4f8cc21](https://github.com/kc-workspace/dotfiles/commit/4f8cc21aab121d126f4b05ebbd3f5345ea30d521))
- **deps:** Upgrade tools in mise to latest version by @kamontat ([21b60ce](https://github.com/kc-workspace/dotfiles/commit/21b60ce98316871c2c7905c515923cd391046a74))
- **data:** Move dependencies to dockerfile instead for better caching by @kamontat ([0aa0fc4](https://github.com/kc-workspace/dotfiles/commit/0aa0fc4f8f4850db469b010a98991a63b47f95fd))
- **zshrc:** Pass context through zsh templates by @kamontat ([bf75850](https://github.com/kc-workspace/dotfiles/commit/bf7585053031801718daa7e44b0690cd1d49bac7))
- **brew:** Centralize setup and platform binpath by @kamontat ([3619b54](https://github.com/kc-workspace/dotfiles/commit/3619b545ab76ce5e104a281c26265423cf1645d5))
- **script:** If autoinstall brew is enable, execute brew script by @kamontat ([841c4c4](https://github.com/kc-workspace/dotfiles/commit/841c4c48402990252321cfb1a41f3bce1d66e637))
- **zsh:** Update alias czy will no longer init config, use czyi instead by @kamontat ([33cf7b7](https://github.com/kc-workspace/dotfiles/commit/33cf7b74362be8fdd9314ed012beefc8d3bcf868))
- **script:** Add neovim verify on kdf-verify.sh by @kamontat ([d191287](https://github.com/kc-workspace/dotfiles/commit/d191287bfa074165c403734cf8bff4bdf1430057))
- **deps:** Simplify run_as_root control flow by @kamontat ([49285da](https://github.com/kc-workspace/dotfiles/commit/49285da8f6d2920fac050366b8b019e8c86cf4ad))
- **script:** Add log when private key existed by @kamontat ([f7e4216](https://github.com/kc-workspace/dotfiles/commit/f7e4216aa3baeaed6a837bd94a442a915ad269ec))
- **template:** Add brew on actions and docker too by @kamontat ([9590be7](https://github.com/kc-workspace/dotfiles/commit/9590be7a3490a3c751e138b9aef4ac2b8d3e83c6))
- Improve mise main config by @kamontat ([8ea7b6f](https://github.com/kc-workspace/dotfiles/commit/8ea7b6fde1abfd973e8906abbb8b1d188d380d88))
- **deps:** Upgrade chezmoi from v2.70.0 to v2.70.5 by @kamontat ([134fa56](https://github.com/kc-workspace/dotfiles/commit/134fa56b4656201c091ea47797cb618eccd174a1))
- **script:** Mise must be available for kdf-* script by @kamontat ([6b00577](https://github.com/kc-workspace/dotfiles/commit/6b00577e6297fe6a7e45fec4178f2e640fcab7f1))
- **script:** Support use env for key.txt additionally to the manual age decrypt by @kamontat ([cb5b657](https://github.com/kc-workspace/dotfiles/commit/cb5b657637c14b9ac6c99f929c3a6f170f52728d))
- Move some basic featureFlag to base featureFlags by @kamontat ([3366f18](https://github.com/kc-workspace/dotfiles/commit/3366f18b7c2ca2b8b19b7568320f5f50571a6cc4))
- **script:** Add --quiet to mise install cmd by @kamontat ([133a9e5](https://github.com/kc-workspace/dotfiles/commit/133a9e519f8205a5eec29ee2fad5f09a23434511))
- **script:** Improve kdf-verify to finish all before exit with error by @kamontat ([0dfd6ec](https://github.com/kc-workspace/dotfiles/commit/0dfd6ec79144983ce85edf0e952a77c723e08dbf))
- Enable age and 1password after run kdf-setup.sh by @kamontat ([be68622](https://github.com/kc-workspace/dotfiles/commit/be686221101416df3a86f3adea029bf61b5bf8c1))
- **script:** Reduce noise log on install scripts by @kamontat ([d742a51](https://github.com/kc-workspace/dotfiles/commit/d742a512553813349068db76a217894f1adce4d1))
- **script:** Only decrypt age key only if settings.age is true by @kamontat ([7453f85](https://github.com/kc-workspace/dotfiles/commit/7453f851a0106951c46b953dafcb921edcadd859))
- **template:** Support 1password agent for ssh::stm:config flag by @kamontat ([67fce74](https://github.com/kc-workspace/dotfiles/commit/67fce74f12826b439de1807a4178e56dcf61c6fa))
- **featureFlag:** Use age to encrypt public key instead of fetch from 1p by @kamontat ([386f235](https://github.com/kc-workspace/dotfiles/commit/386f23535f61a30b69c9364cf56d6a020ab14efc))
- **template:** Migrate public bitbucket and gitlab ssh key to age encryption by @kamontat ([e4655a2](https://github.com/kc-workspace/dotfiles/commit/e4655a2a9d3b1b6b9ce44b47989f323f8c684494))
- **template:** Separate file parse and support custom file name selector by @kamontat ([07cf199](https://github.com/kc-workspace/dotfiles/commit/07cf199adffbd11903b7a1a1aedec9ea9faa1acb))
- **template:** Prepare for selector by @kamontat ([d2bad77](https://github.com/kc-workspace/dotfiles/commit/d2bad775cad3ffb6d4e444fc66c15acbc24c369a))
- **featureFlag:** Add ssh::stm:config to enable stm config on ssh by @kamontat ([6886b83](https://github.com/kc-workspace/dotfiles/commit/6886b832826006d95f824eaa1558f9d921382da8))
- **template:** Support custom indentKey on global/helpers/format by @kamontat ([e1f3bff](https://github.com/kc-workspace/dotfiles/commit/e1f3bff185287a0e07c29de39e60c6249cacc97d))
- **template:** Move featureFlags/helpers/get to internal by @kamontat ([b5a6309](https://github.com/kc-workspace/dotfiles/commit/b5a6309008132092aead56f829915e777d1be4fd))
- **template:** Move internal helper on featureFlags to internal directory instead by @kamontat ([4305e90](https://github.com/kc-workspace/dotfiles/commit/4305e90727c32de0beb14c0fb4e0e0ffdc4e6cd6))
- Support mustEnable helper to immediately returns empty if featureFlag is not enable by @kamontat ([2ea2bc3](https://github.com/kc-workspace/dotfiles/commit/2ea2bc35ed44b5f782b682cfc723c8961c681b4e))
- **template:** GetData will merge data with overrides when use parent path by @kamontat ([22325d0](https://github.com/kc-workspace/dotfiles/commit/22325d0af52783f1b9e762f606a2ea4c050645e1))
- **template:** All global/helpers/is* will work with if without mustFromJson helper by @kamontat ([a9ce70f](https://github.com/kc-workspace/dotfiles/commit/a9ce70f945955175b5251de8809a0df7ba214d23))
- **template:** Support disable age and 1password data by @kamontat ([6e7eaf5](https://github.com/kc-workspace/dotfiles/commit/6e7eaf5578ab6e790324bdebcd84b94eb8603feb))
- **feature-flags:** Extract helper logic and rename stm aws config by @kamontat ([15020ad](https://github.com/kc-workspace/dotfiles/commit/15020ada2c1adff6bd6bf876b9f025f98d5a5b00))
- **feature-flags:** Rename aws flag and move content by @kamontat ([54ba14c](https://github.com/kc-workspace/dotfiles/commit/54ba14cdc6c6a968300fb2d99367dbb971384f04))
- **data:** Update syntax of featureFlags name by @kamontat ([d0a77a8](https://github.com/kc-workspace/dotfiles/commit/d0a77a89a8b69e798678819f6d574855fc711281))
- **template:** Use age encrypt instead of op cli, significate performance booth! by @kamontat ([f40939a](https://github.com/kc-workspace/dotfiles/commit/f40939a24e0bcee1a6571d31883e0023ba8ec3f1))
- **script:** Add autoremove option for mas in dependencies script by @kamontat ([870fb16](https://github.com/kc-workspace/dotfiles/commit/870fb166cb1026db24c1be613565ca5189e57724))
- **data:** Improve data structure on dependencies.mise by @kamontat ([6457cd6](https://github.com/kc-workspace/dotfiles/commit/6457cd609fb0dac7295a4d3b6440dc32e5763fd0))
- **chezmoi:** Replace template with includeTemplate by @kamontat ([c268311](https://github.com/kc-workspace/dotfiles/commit/c268311c0e3c2510aac55ff6c6bc36f88b9c2be7))
- **template:** Add helpers fn and vars for data management by @kamontat ([91ad495](https://github.com/kc-workspace/dotfiles/commit/91ad49503358174fbb126f8d89bc00882987a53a))
- Sync target and source directories by @kamontat ([107ffdd](https://github.com/kc-workspace/dotfiles/commit/107ffdda8e3ff1bf07d7289041f81eea9b172b6a))
- Sync target and source directories by @kamontat ([066360f](https://github.com/kc-workspace/dotfiles/commit/066360fc6c1bfa9d6e9a57d6476dcfbdfa1d33bb))
- **claude:** Add bartender hooks by @kamontat ([0b27546](https://github.com/kc-workspace/dotfiles/commit/0b2754664ebc3c783642b7317974f87ed872c452))
- **codex:** Update config with codex apps by @kamontat ([ee93410](https://github.com/kc-workspace/dotfiles/commit/ee934106f7f28b0fb09075e95f98873d5442d5b7))
- **script:** `defaults delete` should be optional. ignore the error by @kamontat ([2345a4f](https://github.com/kc-workspace/dotfiles/commit/2345a4fb6072ecdb6fc52f99201627aec7abbba8))
- **data:** Update macos preferences by @kamontat ([8314c8c](https://github.com/kc-workspace/dotfiles/commit/8314c8c62b960393399021af8c80269d4433ef92))
- **macos:** Add keyboard shortcut config by @kamontat ([00c67f3](https://github.com/kc-workspace/dotfiles/commit/00c67f32db96e6ea370ff8c95d254d21e2a7047f))
- **script:** Throw error when user provides more than one dockutil preference by @kamontat ([37136ce](https://github.com/kc-workspace/dotfiles/commit/37136ce26ee6f8104647294d6505f05c9d733703))
- **deps:** Add neovim to mise default list for lite-setup by @kamontat ([10dfa82](https://github.com/kc-workspace/dotfiles/commit/10dfa82ab2118d4eb607bca439581b1e546eea54))
- **vim:** Move neovim installation to mise instead of zinit by @kamontat ([7894ba4](https://github.com/kc-workspace/dotfiles/commit/7894ba42fbd29842606a128d431a76eb6b563b5c))
- **zsh:** Support install neovim from mise additional to zinit by @kamontat ([d1035f5](https://github.com/kc-workspace/dotfiles/commit/d1035f5ded80773d17757d3c862828fe916be858))
- **ssh:** Add 3 more public keys for works by @kamontat ([c281ae2](https://github.com/kc-workspace/dotfiles/commit/c281ae23d74ec7703ec8af217081ac12a7dca66a))
- **git:** For personal, add config suffix (.gitconfig.kc) by @kamontat ([cbbe138](https://github.com/kc-workspace/dotfiles/commit/cbbe1386d8d0e24b4e68b3e472a3f36f09dfb383))
- **ssh:** Use vault uuid instead of vault name when read 1p by @kamontat ([c3b9770](https://github.com/kc-workspace/dotfiles/commit/c3b97702b6652e813938affaafa08a81a5bd591f))
- **git:** Use template + 1password instead of gpg encrypt by @kamontat ([8014218](https://github.com/kc-workspace/dotfiles/commit/80142186570c87155e82f1ee47746feba256d987))
- **ssh:** Move public key to 1password instead of hardcoded on github by @kamontat ([961cc76](https://github.com/kc-workspace/dotfiles/commit/961cc7635b9a9da516f67feae1f8dcfeb6e2bac1))
- **config:** Update claude settings by remove feature-dev by @kamontat ([858411a](https://github.com/kc-workspace/dotfiles/commit/858411a8daa9f1a198b7cc6b9c1a5d986e6b028c))
- **script:** Add zsh and nvim plugins pre-install to kdf-setup.sh script too by @kamontat ([dfcf942](https://github.com/kc-workspace/dotfiles/commit/dfcf94257db4f4a8d0a0ba430b645d658c668b5c))
- **script:** Move scripts/cleanup.sh to kdf-cleanup.sh instead by @kamontat ([1dac38f](https://github.com/kc-workspace/dotfiles/commit/1dac38fa51cd2b6f86767f419481de0d04ef549c))
- **nvim:** Add mason pre-install list by @kamontat ([e90c201](https://github.com/kc-workspace/dotfiles/commit/e90c201cd8de8818bdde1c6e362e82e922df6b03))
- **docker:** Pre-install nvim plugins on build-time by @kamontat ([3679461](https://github.com/kc-workspace/dotfiles/commit/36794616e4a46b6fc71f40f78dae00c7bc33b3c3))
- Use opSignedin instead of profile name for better check 1password status by @kamontat ([0f25db9](https://github.com/kc-workspace/dotfiles/commit/0f25db91ede7393297e517dc47cc8e1c274e891c))
- **kube:** Use 1password + template instead of gpg encryption by @kamontat ([058bb05](https://github.com/kc-workspace/dotfiles/commit/058bb05211af01529de3277eb52b21e07d98e060))
- Use 1pass acount mode on machine; otherwise, use service by @kamontat ([7e52c10](https://github.com/kc-workspace/dotfiles/commit/7e52c100ae3fb90e29bf691267f27ec300c5140c))
- Sync target and source directories by @kamontat ([def265b](https://github.com/kc-workspace/dotfiles/commit/def265b565a1fbf048d06fb5018e41d8be6bf03d))
- Sync target and source directories by @kamontat ([e2e0597](https://github.com/kc-workspace/dotfiles/commit/e2e059772961436f447126518cc7db98e3adc000))
- Support optionally download aws-client vpn config from 1password by @kamontat ([d1f7726](https://github.com/kc-workspace/dotfiles/commit/d1f772615cf40077447ba214184b7b4d80d17038))
- **ssh:** Use template + 1password instead of gpg encrypt by @kamontat ([dcd4c8c](https://github.com/kc-workspace/dotfiles/commit/dcd4c8c6de47e82202fa7f1f72853b28d52e4c78))
- Upgrade chezmoi from v2.64.0 to v2.70.0 by @kamontat ([0cebfa3](https://github.com/kc-workspace/dotfiles/commit/0cebfa37eae1ebbcba10d9ace57a299bc58bb69c))
- Move mise.toml from Documents to root folder by @kamontat ([57dd842](https://github.com/kc-workspace/dotfiles/commit/57dd842b131f10abfd6bd2177783c61c4ebf66f7))
- **zsh:** Separate chezmoi init and apply by @kamontat ([829d606](https://github.com/kc-workspace/dotfiles/commit/829d6065879e30c002c1e3a1f2383ce3acd57e22))
- **data:** Move duplicate dynamic data to chezmoi.yaml instead by @kamontat ([c9b317f](https://github.com/kc-workspace/dotfiles/commit/c9b317f235f041eebd822ed0790bba4157e3b62a))
- **zsh:** Update czs to returns absolute path for easy copy by @kamontat ([b44329c](https://github.com/kc-workspace/dotfiles/commit/b44329cd8ed9d5d5f4eaa7e5fffce4c307172c79))
- **script:** Prerequisite will fail if some prerequisite command is missing by @kamontat ([cce89d5](https://github.com/kc-workspace/dotfiles/commit/cce89d52206da841675eb7fa34ba85c5b97ef456))
- **script:** Move brew install to install-pkgs instead of prerequisite by @kamontat ([b1a7abe](https://github.com/kc-workspace/dotfiles/commit/b1a7abe67b747c4f8c907b8fce9e617959603e20))
- **script:** Move mise install to setup-mise instead of prerequisite script by @kamontat ([649f995](https://github.com/kc-workspace/dotfiles/commit/649f9958c3d57ab1439cc0f49e8a9b8f46820ee6))
- **zsh:** New `czu` for update chezmoi from repo by @kamontat ([5cb7e33](https://github.com/kc-workspace/dotfiles/commit/5cb7e3382c3b789bc2213c5f1b1ed37a6d86974c))
- **script:** Force 1password to always use personal account by @kamontat ([5bca858](https://github.com/kc-workspace/dotfiles/commit/5bca858458b5400297e6e07d74ea5895028efe8d))
- **deps:** Upgrade chezmoi global to same version as dotfiles by @kamontat ([dfcde21](https://github.com/kc-workspace/dotfiles/commit/dfcde21357a7ee52e69e4069fd57a12ea44718b2))
- **ghostty:** Use default keybind from ghostty by @kamontat ([acef3de](https://github.com/kc-workspace/dotfiles/commit/acef3de64e1881144aafce17d9afa63d6e620823))
- Sync target and source directories by @kamontat ([c83b934](https://github.com/kc-workspace/dotfiles/commit/c83b93407c0f233d76b41eaf0bc14be3efb8ce89))
- Sync target and source directories by @kamontat ([d708a90](https://github.com/kc-workspace/dotfiles/commit/d708a9059cb4d75ca80d7afe2307bd065d5473fa))
- Update homebrew list for mac machine by @kamontat ([59212de](https://github.com/kc-workspace/dotfiles/commit/59212de71156192dfb7ae8ab0587e814ecbb68b7))
- **git:** Use personal config at home on docker by @kamontat ([df03ae5](https://github.com/kc-workspace/dotfiles/commit/df03ae591d5330e47d0f19f28a01956f229cedaf))
- Sync target and source directories by @kamontat ([6561d2b](https://github.com/kc-workspace/dotfiles/commit/6561d2b754fe821e217a67b58dfd66eaa0f43631))
- Warprc support linux mode by @kamontat ([1fd3617](https://github.com/kc-workspace/dotfiles/commit/1fd361741c2c49524d8024e1f9aec3ad4e5f4af8))

### Fixed

- **data:** I install the beta version :sorry: by @kamontat ([bbd6dd1](https://github.com/kc-workspace/dotfiles/commit/bbd6dd1ea0350c2df8dc34ab014b6d9346cfe50d))
- **data:** Pin brave origin in dock instead by @kamontat ([617c1fd](https://github.com/kc-workspace/dotfiles/commit/617c1fd8615c636d99df09755bdc8b33f3481845))
- **linux:** Gpg in debian based should use gnupg instead of gpg by @kamontat ([afb66b0](https://github.com/kc-workspace/dotfiles/commit/afb66b0e6be18772e235c140f8a534eb676b315e))
- **docker:** Try brew install with prefetch by @kamontat ([b94feeb](https://github.com/kc-workspace/dotfiles/commit/b94feeb3700f05d10075277f8779d4b9ad7f84af))
- Remove sandbox warning from actions by @kamontat ([00ab835](https://github.com/kc-workspace/dotfiles/commit/00ab83570a53494ae44cd396d868bb624913cb34))
- **docker:** Update Dockerfile to improve package installation and caching by @kamontat ([52321aa](https://github.com/kc-workspace/dotfiles/commit/52321aa7398f1197371dc6fd6311821a7bf729d5))
- **script:** Update featureflag-nvim script to output correct message by @kamontat ([2904e05](https://github.com/kc-workspace/dotfiles/commit/2904e05478682279d8d149ec5dddf449b4badb9c))
- **docker:** Add missing deps recommended by brew by @kamontat ([e89cab8](https://github.com/kc-workspace/dotfiles/commit/e89cab815ecaf1c2b1443a81dbc4c51017e35a8f))
- Remove unnecessary punctuation in bubblewrap comment for clarity by @kamontat ([5f81fcf](https://github.com/kc-workspace/dotfiles/commit/5f81fcffca8ce079c56612db9fe39a184bce8428))
- To use unofficial-builds, your compile must be false by @kamontat ([e6f2f6b](https://github.com/kc-workspace/dotfiles/commit/e6f2f6b2224acd99c03f43e1d47882afd178c904))
- **flags:** Add flavor configuration for unofficial Node.js builds by @kamontat ([d58bbe6](https://github.com/kc-workspace/dotfiles/commit/d58bbe6be69bcfb0ea0555937394a66e82a32e0a))
- **script:** Improve logging for nvim sync and install processes by @kamontat ([c2f3701](https://github.com/kc-workspace/dotfiles/commit/c2f3701ce088b5ec774cb9f5281015218d34a596))
- **script:** Remove --quiet flag from mise install commands for better visibility by @kamontat ([8caafa7](https://github.com/kc-workspace/dotfiles/commit/8caafa7e4a05586cda5868550c49f8412d876950))
- **docker:** Missing sudo apk by @kamontat ([a9b71dc](https://github.com/kc-workspace/dotfiles/commit/a9b71dc933d3b30439f8b4b1189723856522a412))
- **docker:** Add dependencies for compile python in docker by @kamontat ([a9afd08](https://github.com/kc-workspace/dotfiles/commit/a9afd082ba7f2a940fb28006b455b9183da359ca))
- **data:** Latest changes cause apt and apk to always run by @kamontat ([2c0cc54](https://github.com/kc-workspace/dotfiles/commit/2c0cc54e8585a766a2325a6527d37b74c780657c))
- **docker:** Update dependency installation in Dockerfile for clarity by @kamontat ([8eec186](https://github.com/kc-workspace/dotfiles/commit/8eec1869d88d55da04d47c0384bbf9a6a4d94914))
- **docker:** Add build-base to alpine as required by python-build in mise by @kamontat ([81e859f](https://github.com/kc-workspace/dotfiles/commit/81e859ffd05f946597e95de4473f4ea1b7a497e9))
- **script:** Apt and apk will run even if packages is empty depends on auto* setting by @kamontat ([dbc6ae2](https://github.com/kc-workspace/dotfiles/commit/dbc6ae21a0ad3c44e1b76a8d868a49398c607ff3))
- **script:** Zshrc should not contains brew command check as brew is optional by @kamontat ([acdd193](https://github.com/kc-workspace/dotfiles/commit/acdd193627d6c7ad19455ced7a528d60f163b826))
- **docker:** Alpine missing bash command by @kamontat ([3b2f97e](https://github.com/kc-workspace/dotfiles/commit/3b2f97ee80a5b833bbfd76b93cee47b3ab2c6a23))
- `brew bundle install --quiet` cause ci to flaky by @kamontat ([938d66d](https://github.com/kc-workspace/dotfiles/commit/938d66d465e7a09367a254ce47bf7d719ba1651a))
- **docker:** Use full path when execute kdf-* script on docker by @kamontat ([703161b](https://github.com/kc-workspace/dotfiles/commit/703161b79e59dd070258f5f6d835f547ad51173a))
- **kdf-utils:** Improve brew command detection order in _brew function by @kamontat ([11f5a4f](https://github.com/kc-workspace/dotfiles/commit/11f5a4f2d6c3d2211b912ddccae9754afeb53cdf))
- **kdf-utils:** Activate brew before verifying its version by @kamontat ([9c05473](https://github.com/kc-workspace/dotfiles/commit/9c054738dc578b9709d8d48fc53f3560ef2f29ef))
- **kdf-utils:** Use templated brew helper in verify flow by @kamontat ([a1398c3](https://github.com/kc-workspace/dotfiles/commit/a1398c318a010b3b6356b2f8b444fcb342b60070))
- **ci:** Run kdf tasks with zsh shell by @kamontat ([908a789](https://github.com/kc-workspace/dotfiles/commit/908a78931798d89009f728e474128b3a15025a4d))
- **script:** Verify brew doctor should be optional by @kamontat ([052dbe7](https://github.com/kc-workspace/dotfiles/commit/052dbe77b8a7169494e450eb43cc4f07017d1d2e))
- **script:** Missing new kdf-utils/brew.sh by @kamontat ([5a7b384](https://github.com/kc-workspace/dotfiles/commit/5a7b38469d3b77110fcfe61ed3456d84b9983da7))
- **script:** Kdf-verify will try to load brew env before execute by @kamontat ([51f51e0](https://github.com/kc-workspace/dotfiles/commit/51f51e0cffa4f85101e7386c1f304b86cbcd38d5))
- **script:** When brew autoinstall is enable, but no packages defined script will be fails by @kamontat ([15e5176](https://github.com/kc-workspace/dotfiles/commit/15e5176aef0d45167a07a6d7e0af47171618a7af))
- **chezmoi:** Harden CI env check and remove shell tracing by @kamontat ([426189c](https://github.com/kc-workspace/dotfiles/commit/426189c45b60ec291cea9342d368fdf4d611ab47))
- Update due to behavior changes by @kamontat ([c5de3e3](https://github.com/kc-workspace/dotfiles/commit/c5de3e32345bf22c0e6c3342081d97332a53b3a1))
- Correct function name from mise_activate to _mise_activate in cleanup scripts by @kamontat ([9ac4be7](https://github.com/kc-workspace/dotfiles/commit/9ac4be7ca740f59a1cabf0caae9a3bfb52813016))
- **ubuntu:** Install git package by default by @kamontat ([d599c29](https://github.com/kc-workspace/dotfiles/commit/d599c2919137a12e4ee05bdc7860f5aec83496a5))
- **script:** Ensure installation message for Homebrew is displayed correctly by @kamontat ([bde202a](https://github.com/kc-workspace/dotfiles/commit/bde202ac8ab2db4f1849395444bef3c998a695e9))
- **script:** Handle GITHUB_ACTIONS variable safely in decrypt-private-key script by @kamontat ([ee5d553](https://github.com/kc-workspace/dotfiles/commit/ee5d553a85dc5377e959dd13b5f1c020f7421b92))
- **script:** Use pipe instead of stdout redirection by @kamontat ([b0ed8c6](https://github.com/kc-workspace/dotfiles/commit/b0ed8c605bbd59cf06774cdc4ff31e5271d5ae81))
- Key.txt.age should be in chezmoi source dir, not root by @kamontat ([bf9ec61](https://github.com/kc-workspace/dotfiles/commit/bf9ec61436a757c73de3906a6aca7afcdfbf99d8))
- Change chezmoi init option from --verbose to --debug for better troubleshooting by @kamontat ([a5563c8](https://github.com/kc-workspace/dotfiles/commit/a5563c8d192066ea3c7978ef8e8966d8074167fc))
- Ensure mise is activated in _main function and remove duplicate activation in _verify_mise by @kamontat ([a9ac3d8](https://github.com/kc-workspace/dotfiles/commit/a9ac3d8d4759f06c99453dbb225398b4c42453fc))
- **cleanup:** Replace chezmoi destroy with chezmoi purge in cleanup script by @kamontat ([49f5b54](https://github.com/kc-workspace/dotfiles/commit/49f5b546eb1d97c9ad90b9d54bf833fd21df1d60))
- Set -o pipefail didn't support on github actions by @kamontat ([10df25d](https://github.com/kc-workspace/dotfiles/commit/10df25d08ac2bd98364e9a31126f6e473b1b737a))
- **script:** Dockutil didn't reset all apps from plist, and fix typo by @kamontat ([39109f5](https://github.com/kc-workspace/dotfiles/commit/39109f5a3b03f0753c99663cee4b2dbc5bd7c82f))
- **script:** Incorrect args order on dockutil command by @kamontat ([dd0dd30](https://github.com/kc-workspace/dotfiles/commit/dd0dd30cde8d2ecb97df20be2ed70ea30a8b1607))
- **script:** Missing space between custom args in dockutil cli by @kamontat ([349e9ae](https://github.com/kc-workspace/dotfiles/commit/349e9aef55220bc32c675cf13f08e93c6d4960da))
- **script:** Mas reset is optional, if might fail if not cache available locally by @kamontat ([f381c57](https://github.com/kc-workspace/dotfiles/commit/f381c574097ef96f4a7967eae668e5437320ede8))
- Streamline brew command handling in dependencies script by @kamontat ([fdde6ad](https://github.com/kc-workspace/dotfiles/commit/fdde6ad8b113c214bd32ca90d6184d8346670d93))
- Update private_settings.json for improved configuration options by @kamontat ([774310f](https://github.com/kc-workspace/dotfiles/commit/774310f97a0826d25e74460fdf4772cfedce4edf))
- Format serena-hooks.json for consistency by @kamontat ([0f2bcf5](https://github.com/kc-workspace/dotfiles/commit/0f2bcf51dc02c9bd054d33df91da76a2e8635dcb))
- Up to date .gitconfig file by @kamontat ([7f56b72](https://github.com/kc-workspace/dotfiles/commit/7f56b721c293e94d48afdb3e1b52c2404520df60))
- **template:** Up to date template in warprc by @kamontat ([a0986f3](https://github.com/kc-workspace/dotfiles/commit/a0986f3b1bd9669195a0d98542e182a26301334a))
- **template:** FeatureFlags/internal/get selector check didn't returns correct result by @kamontat ([8933747](https://github.com/kc-workspace/dotfiles/commit/8933747e1bfffa2f3c99fb182e8b785be638664e))
- Newline + indent didn't quite right by @kamontat ([4814a4e](https://github.com/kc-workspace/dotfiles/commit/4814a4e180c076b9b9a0e8b4eae6a4e7f51a4b79))
- **template:** Simplify isDisable helper by removing unnecessary context and flag handling by @kamontat ([d8940ff](https://github.com/kc-workspace/dotfiles/commit/d8940ff1ece92f8b5de3de2ad6b7d0ec8798747d))
- **chezmoi:** Replace override arrays instead of concat by @kamontat ([bab4f76](https://github.com/kc-workspace/dotfiles/commit/bab4f76e71b385fe31ee9caa9c19bca7d9517489))
- **template:** Wrong helper name cause inf loop by @kamontat ([611f07d](https://github.com/kc-workspace/dotfiles/commit/611f07d30b320940c3e5e893936e99310461afd5))
- **script:** Invalid defaults value for setting in example file by @kamontat ([5d6d066](https://github.com/kc-workspace/dotfiles/commit/5d6d06655cc2401b1b45ba4b245ad6a04810635f))
- **helper:** When merge list, make sure item unique by @kamontat ([4365c60](https://github.com/kc-workspace/dotfiles/commit/4365c609d218a4a89641ad236315ef19e9d3dae7))
- **warprc:** Support warp to personal, work, and home directory by @kamontat ([7d90509](https://github.com/kc-workspace/dotfiles/commit/7d90509c8020e9dabdf5c8346190290ac38db582))
- **core:** Generated chezmoi.yaml is invalid by @kamontat ([17df466](https://github.com/kc-workspace/dotfiles/commit/17df4662b524a68a93e8ed714c3a5dec3234e060))
- **script:** Kdf-setup.sh didn't have zinit by @kamontat ([6ae1490](https://github.com/kc-workspace/dotfiles/commit/6ae149010d6cad644d8372a46e28bcb81c9c26f8))
- **script:** Setup-secrets.sh fail when GPG_FINGERPRINT is missing by @kamontat ([6970e92](https://github.com/kc-workspace/dotfiles/commit/6970e92a20413787cca89e1a9d70f920cc9747f6))
- Ensure neovim to loaded before run nvim cli by @kamontat ([6342e0d](https://github.com/kc-workspace/dotfiles/commit/6342e0db8e5fd7885cfebbafcf5df93d72a25ca5))
- **core:** .global.profile didn't available on first run by @kamontat ([c526265](https://github.com/kc-workspace/dotfiles/commit/c526265b9086c999a175572c959539358d8db7d2))
- Use get.chezmoi.io instead of git.io/chezmoi by @kamontat ([8727e0a](https://github.com/kc-workspace/dotfiles/commit/8727e0a69b0e128cb5c64881381282858fe834a3))
- **ssh:** Invalid indent (too many empty line) by @kamontat ([7fd9a6d](https://github.com/kc-workspace/dotfiles/commit/7fd9a6dc2413a687d43dca3f14b5236e3e60960f))
- **core:** Update reference to remove `~/Documents` instead use `~/Works` or `~/Personal` by @kamontat ([5cdc518](https://github.com/kc-workspace/dotfiles/commit/5cdc5188c6d0b950848a64c64a44f35ba83e9afa))
- **preferences:** Dockutil didn't works on others section by @kamontat ([a98470e](https://github.com/kc-workspace/dotfiles/commit/a98470e98311415d735337f6b359f00377f898df))
- **script:** Brew_bin didn't resolve path correctly by @kamontat ([8aa4533](https://github.com/kc-workspace/dotfiles/commit/8aa45332c191b12abcf3fa8426a22337bb3af641))
- Invalid chezmoi template on linux machine by @kamontat ([8a8b6da](https://github.com/kc-workspace/dotfiles/commit/8a8b6da6e37e0600973737957519ba4ec6dce429))
- Chezmoi.yaml generate fail on linux machine by @kamontat ([f17e37d](https://github.com/kc-workspace/dotfiles/commit/f17e37d031f5ae5ea5860a50442d761b2e8d67bc))
- **gh:** Gh always use 4 space indent by @kamontat ([eb59be9](https://github.com/kc-workspace/dotfiles/commit/eb59be98b18bc7c88779a72b97905498498b97eb))
- **script:** Op signin didn't works on new machine by @kamontat ([8aee448](https://github.com/kc-workspace/dotfiles/commit/8aee4480ba56360ce0110e4d4bc53c25f873a64a))
- **script:** Mas install didn't works when newly install because path is not load yet by @kamontat ([09a0dd1](https://github.com/kc-workspace/dotfiles/commit/09a0dd1ec84af37b1cae7f41e038689225b71fab))

## [0.7.0](https://github.com/kc-workspace/dotfiles/compare/v0.6.0...v0.7.0) - 2026-05-18

### Added

- **zshrc:** Support both vscode and vscode-insider by @kamontat ([b3038ca](https://github.com/kc-workspace/dotfiles/commit/b3038ca2f6f6346ee300c57d55b6fc9cf620d803))

### Changed

- Sync target and source directories by @kamontat ([827fcf3](https://github.com/kc-workspace/dotfiles/commit/827fcf3e282f4e3fa0da3aaa9ea54b928801250c))
- Sync target and source directories by @kamontat ([f214e1a](https://github.com/kc-workspace/dotfiles/commit/f214e1a19bb749dc9236cc1cf2077ce6d0b4f2de))
- Sync target and source directories by @kamontat ([c2d8c9f](https://github.com/kc-workspace/dotfiles/commit/c2d8c9f6f65d3fd9a2540fc5d4d0aacafb36775e))
- **zsh:** Update forgecode with custom config path at /.config by @kamontat ([9abc7a8](https://github.com/kc-workspace/dotfiles/commit/9abc7a86e2c4e5f9488a180455d33db4491c2542))
- Sync target and source directories by @kamontat ([56cb91d](https://github.com/kc-workspace/dotfiles/commit/56cb91dbe33d315a4c20574ee26941131ece1675))
- Sync target and source directories by @kamontat ([afaf8e1](https://github.com/kc-workspace/dotfiles/commit/afaf8e15c435aaebfbb397692f65d50c236154ee))
- Sync target and source directories by @kamontat ([039b5f3](https://github.com/kc-workspace/dotfiles/commit/039b5f3c87ee3e6d91bad5a157e4fcc1465d00c0))
- Sync target and source directories by @kamontat ([6486130](https://github.com/kc-workspace/dotfiles/commit/6486130654f13f48bbfc0a7f779b6fefeee31896))
- Sync target and source directories by @kamontat ([d0091d2](https://github.com/kc-workspace/dotfiles/commit/d0091d22e67820ccfbf2d42b29f135b5bd7e2adb))
- Sync target and source directories by @kamontat ([28c3b00](https://github.com/kc-workspace/dotfiles/commit/28c3b009a970d1ca5b19ffc7209a07e1bb11d969))
- Sync target and source directories by @kamontat ([c35aa61](https://github.com/kc-workspace/dotfiles/commit/c35aa61688c220c56470d81f63df01f476870d70))
- Sync target and source directories by @kamontat ([48f6bdd](https://github.com/kc-workspace/dotfiles/commit/48f6bdd646fe47720c7b3666f4da909576782915))
- Sync target and source directories by @kamontat ([e463fec](https://github.com/kc-workspace/dotfiles/commit/e463fec147c301683c6b969fa19d1043056863f3))
- Sync target and source directories by @kamontat ([8931ab8](https://github.com/kc-workspace/dotfiles/commit/8931ab8b2646377a27cc87fbc883417a934d6789))
- Sync target and source directories by @kamontat ([6957000](https://github.com/kc-workspace/dotfiles/commit/695700038dc355e98f0c613dff53b82fcc1146d4))

### Fixed

- Documents should not be created on linux machine by @kamontat ([da3369e](https://github.com/kc-workspace/dotfiles/commit/da3369e513b8ef23367104078597b2319f46e524))
- **forge:** Update default session model by @kamontat ([daf94cc](https://github.com/kc-workspace/dotfiles/commit/daf94ccbf880da0f8cdea98f23e309433e5c8889))
- **zsh:** Forgecode set up didn't work with zinit by @kamontat ([3b58467](https://github.com/kc-workspace/dotfiles/commit/3b5846793adf4044e1a1a0bd3d74056b2fd115d9))
- **zsh:** Use $HOME instead of ~ (it won't works on export) by @kamontat ([95e4525](https://github.com/kc-workspace/dotfiles/commit/95e4525d3ab97947ad7be5af6189604205fc441c))

## [0.6.0](https://github.com/kc-workspace/dotfiles/compare/v0.5.0...v0.6.0) - 2026-04-07

### Added

- **zshrc:** Support windsurf terminal detection for starship theme by @kamontat ([aa99bf4](https://github.com/kc-workspace/dotfiles/commit/aa99bf4b38df8a520c5ddb00ed749f2ea5e70b41))
- **zsh:** Add environment variables to disable telemetry by @kamontat ([55834e8](https://github.com/kc-workspace/dotfiles/commit/55834e81b7948d893be1f7fbcd9797c2919d0860))

### Changed

- **script:** Move mise docker to before everything by @kamontat ([19fbaad](https://github.com/kc-workspace/dotfiles/commit/19fbaad7eff771f3099f7dda4d00c6ced53004e5))
- **script:** Add mise doctor when set up mise by @kamontat ([41ba5b2](https://github.com/kc-workspace/dotfiles/commit/41ba5b27b9ce80f13b92732f47104947cd6f420a))
- **dep:** Upgrade chezmoi from v2.69.1 to v2.70.0 by @kamontat ([1e84038](https://github.com/kc-workspace/dotfiles/commit/1e840381d71d07a719a34eaaf5d9b6e92fba9e17))
- Sync target and source directories by @kamontat ([a0bff52](https://github.com/kc-workspace/dotfiles/commit/a0bff524122828c8e068732628e977c10d2294d0))
- Sync target and source directories by @kamontat ([188838e](https://github.com/kc-workspace/dotfiles/commit/188838e1ab6c9a17a6b0dc22e545c08f9e5efd30))
- Sync target and source directories by @kamontat ([7f90f91](https://github.com/kc-workspace/dotfiles/commit/7f90f912c67b8b615e7e34c7aab3e9fa43a002ba))
- Sync target and source directories by @kamontat ([1126223](https://github.com/kc-workspace/dotfiles/commit/112622365451272efbde2994f4c018d0d6971a69))
- Sync target and source directories by @kamontat ([d8b1d6a](https://github.com/kc-workspace/dotfiles/commit/d8b1d6a852890b0275db437bd1e2eb050cd2255b))
- Sync target and source directories by @kamontat ([4303c54](https://github.com/kc-workspace/dotfiles/commit/4303c5468bc45697da263c8478e37cb92591d3b6))
- **codex:** Reconfig codex config for actual usage by @kamontat ([4086b4a](https://github.com/kc-workspace/dotfiles/commit/4086b4a3e85d8bc44c6b4a5acb4907a9091be6a2))
- **starship:** Change starship copilot to starship-minimal by @kamontat ([c6d1906](https://github.com/kc-workspace/dotfiles/commit/c6d190629dd1f7fecd897277ae3f13b5e445d6f4))
- **codex:** Reorganize config.toml and add json schema by @kamontat ([cfe3fdf](https://github.com/kc-workspace/dotfiles/commit/cfe3fdf830cc3ac885093a7338886ea772a4d6d0))
- Upgrade opencode plugin to latest version by @kamontat ([2e070ea](https://github.com/kc-workspace/dotfiles/commit/2e070ea1ffa726618649d86dcf7975ae9b65508f))
- Sync target and source directories by @kamontat ([b4267d7](https://github.com/kc-workspace/dotfiles/commit/b4267d71e48cb743a6a0dd5c90cd1897175ca62d))
- Sync target and source directories by @kamontat ([ca5b24c](https://github.com/kc-workspace/dotfiles/commit/ca5b24c64c0fea1ba9fd430c31f475fbd198fc84))
- Sync target and source directories by @kamontat ([0ad06c2](https://github.com/kc-workspace/dotfiles/commit/0ad06c20cc63bcda92b3251ba3d331ecb6b7de21))
- Sync target and source directories by @kamontat ([dce30f4](https://github.com/kc-workspace/dotfiles/commit/dce30f48e7ed4a9ba1ed7829277aa8cd4a327d64))
- Sync target and source directories by @kamontat ([1d40a71](https://github.com/kc-workspace/dotfiles/commit/1d40a7151ecf47d8cf26fbbd6b43fc8b4163c2e1))
- Sync target and source directories by @kamontat ([3054f29](https://github.com/kc-workspace/dotfiles/commit/3054f2987d107ce5837639db90a1f774cd6b5772))
- Sync target and source directories by @kamontat ([0c34b96](https://github.com/kc-workspace/dotfiles/commit/0c34b969ecd83bbbc5dd7bad1e37d3915258dfa0))
- Sync target and source directories by @kamontat ([c20c0f9](https://github.com/kc-workspace/dotfiles/commit/c20c0f96ebeaa5095c075741f8cbd104e41a4dca))
- Sync target and source directories by @kamontat ([5b13446](https://github.com/kc-workspace/dotfiles/commit/5b13446188b011786d8aa14c19538e085b8bd847))
- Sync target and source directories by @kamontat ([a765335](https://github.com/kc-workspace/dotfiles/commit/a765335de94c548aab011d6513ae1a144f62e2b9))
- Sync target and source directories by @kamontat ([7bf4cb3](https://github.com/kc-workspace/dotfiles/commit/7bf4cb3f08c4d187df5a54bb535491e66bcb8081))
- Sync target and source directories by @kamontat ([4f4bd9c](https://github.com/kc-workspace/dotfiles/commit/4f4bd9c58ff7eb00c09b21924107a9e534241a48))

### Fixed

- **script:** Use mise --version instead of doctor when set up mise by @kamontat ([8023fc6](https://github.com/kc-workspace/dotfiles/commit/8023fc686f3e9c9f787c26f55c1cc5bd50e7ba6b))
- **dep:** Upgrade python from v3.13.1 to v3.13.12 fixes `No GitHub artifact attestations` error by @kamontat ([1885488](https://github.com/kc-workspace/dotfiles/commit/1885488780c7780bb9404e762626072e51c7f2b4))
- **settings:** Add ralph-loop plugin to enabledPlugins in settings.json by @kamontat ([f8026d3](https://github.com/kc-workspace/dotfiles/commit/f8026d30d081c2e04a8b278a65dbdbc28431a67f))
- **settings:** Add JSON schema reference to settings.json by @kamontat ([dc66be9](https://github.com/kc-workspace/dotfiles/commit/dc66be97d83e8dc3916323bf4e4c210ab1c5da44))

## [0.5.0](https://github.com/kc-workspace/dotfiles/compare/v0.4.0...v0.5.0) - 2026-02-02

### Added

- Add support for apk package management in installation scripts by @kamontat ([53ad515](https://github.com/kc-workspace/dotfiles/commit/53ad51556c5f3c09e2b728e0375ff24e202acdff))
- Add Dockerfile for Alpine-based environment setup by @kamontat ([ba4d530](https://github.com/kc-workspace/dotfiles/commit/ba4d530f8c1b366253716efe48a096fa315a8137))
- **docker:** Improve dockerfile and build process by @kamontat in [#28](https://github.com/kc-workspace/dotfiles/pull/28)
- **script:** Support install brew command without install any packages by @kamontat ([9b89df0](https://github.com/kc-workspace/dotfiles/commit/9b89df0f37a0245719b9b411efb940fe03bda36a))
- Add okta-verify to brew by @kamontat ([3f23519](https://github.com/kc-workspace/dotfiles/commit/3f23519be212a493a030df98f4714b73d1f53ec5))
- **deps:** Support custom env for HOMEBREW installation by @kamontat ([4436fdf](https://github.com/kc-workspace/dotfiles/commit/4436fdf20b9b0c50b89c8a084313525f56a93f59))
- **data:** Improve dependencies management on chezmoi with platform and os separation by @kamontat ([5751c95](https://github.com/kc-workspace/dotfiles/commit/5751c9587f275046937596bbc88191f132fffc64))
- **tool:** Migrate fzf from mise to zinit by @kamontat ([28bd4fc](https://github.com/kc-workspace/dotfiles/commit/28bd4fcd97de68dd0f16e381d1662ec6651cdd1a))
- Support install homebrew before if not existed by @kamontat ([f244acd](https://github.com/kc-workspace/dotfiles/commit/f244acd69d00289920e6a40bb08c12bbd857cd3d))
- **docker:** Support multiple base image by @kamontat ([6c15df7](https://github.com/kc-workspace/dotfiles/commit/6c15df7cc0775216d3bf262b64394b05d8d86cb2))
- Add linuxbrew to dockerfile by @kamontat ([0500ac2](https://github.com/kc-workspace/dotfiles/commit/0500ac24ad444f5f21817a65ec09234849a0c302))
- **script:** Update before package.json script to use dynamic rule for loading brew and apts by @kamontat ([5dfba2b](https://github.com/kc-workspace/dotfiles/commit/5dfba2b93e0020d8c29f4f71bc5143d278123a0f))
- **brew:** Add environment configuration for Homebrew settings by @kamontat ([662085a](https://github.com/kc-workspace/dotfiles/commit/662085a5e838354116163ca1b8bf99275eaf8f27))
- Set XDG_* for zsh for better cross-platform support by @kamontat ([ba160d8](https://github.com/kc-workspace/dotfiles/commit/ba160d893c8cea144c16505b02eea2842e313a35))
- Support rename ghostty title based on Timings syntax by @kamontat ([6f11b37](https://github.com/kc-workspace/dotfiles/commit/6f11b374b5104f50b3819e43646ba0e5dbffb274))
- **zsh:** Add aliases for chezmoi status and diff commands by @kamontat ([31dbe2e](https://github.com/kc-workspace/dotfiles/commit/31dbe2ecf8e366245f697c34dace3e79e9af46d5))
- Remove prompts database and empty directory by @kamontat ([ad993d6](https://github.com/kc-workspace/dotfiles/commit/ad993d678f45a3b6083e3570a2a70c01cb4bb2d4))

### Changed

- Sync target and source directories by @kamontat ([06ffff6](https://github.com/kc-workspace/dotfiles/commit/06ffff67b64531c42648d4b8613b2da40510945d))
- Sync target and source directories by @kamontat ([cb9238d](https://github.com/kc-workspace/dotfiles/commit/cb9238d23f0234c70592a6b9f2fcced649575fe9))
- Sync target and source directories by @kamontat ([0d69d10](https://github.com/kc-workspace/dotfiles/commit/0d69d10ab7e8e317fbf5f939688f6e21144b214f))
- Sync target and source directories by @kamontat ([33439ab](https://github.com/kc-workspace/dotfiles/commit/33439ab7676701e32114b501382c4b3dd05b2462))
- Sync target and source directories by @kamontat ([701d22d](https://github.com/kc-workspace/dotfiles/commit/701d22d52ccd13cd9a9cecd83d73d6219f3b16d2))
- Sync target and source directories by @kamontat ([9d86f96](https://github.com/kc-workspace/dotfiles/commit/9d86f961e4cf5f14f6bcd81fee07e7bdf74cb52f))
- **docker:** Improve dockerfile to minimize unused files by @kamontat ([49bd675](https://github.com/kc-workspace/dotfiles/commit/49bd675c8a1537298fe8ea32e10572306514792f))
- Change mise._settings.enabled to mise._settings.install instead by @kamontat ([1786840](https://github.com/kc-workspace/dotfiles/commit/1786840968bf29c365e44956115ba7a1cc1c6bff))
- Sync target and source directories by @kamontat ([4495a8e](https://github.com/kc-workspace/dotfiles/commit/4495a8ec6784398d402a4db0a72ac33719d01d70))
- **docker:** Support dynamic set KCDF_REPO, KCDF_REF, and KCDF_SHA variable via github actions by @kamontat ([343d4f5](https://github.com/kc-workspace/dotfiles/commit/343d4f5f87d33cf504ef9b861a0356cc94cc3b9e))
- Move brew path finder to template by @kamontat ([c4264d3](https://github.com/kc-workspace/dotfiles/commit/c4264d33ed90bf4fe506477f0969d19b40b56b42))
- **docker:** Avoid duplicate installation since linuxbrew will be install via chezmoi script anyway by @kamontat ([94284f6](https://github.com/kc-workspace/dotfiles/commit/94284f6670bda821ab9feab72dd70dc56d4a7a17))
- Remove unnecessary init and cdreplay by @kamontat ([4d5e38d](https://github.com/kc-workspace/dotfiles/commit/4d5e38dcf6b6fad3ce2d4e2910164a653ea56b80))
- **zsh:** Add apps support lazy config by @kamontat ([bd617fb](https://github.com/kc-workspace/dotfiles/commit/bd617fb826c40fe840396bbefab3f5d50e479cb3))
- **zsh:** Update zshrc by utilize chezmoi template instead of separate file by @kamontat ([1a9ceb9](https://github.com/kc-workspace/dotfiles/commit/1a9ceb927dcafbda6a01febe4318114e0004af46))
- **mise:** Use shell alias for admin script instead of task in mise Works by @kamontat ([11308b6](https://github.com/kc-workspace/dotfiles/commit/11308b6e85dbbd9d1c94b1a41f8a4ab218409dc8))
- Remove lock file from managed by chezmoi by @kamontat ([c3edc88](https://github.com/kc-workspace/dotfiles/commit/c3edc882566d9dbfcb91f61619e3b11fb485fb35))
- **brew:** Show install times by default by @kamontat ([d54bd3a](https://github.com/kc-workspace/dotfiles/commit/d54bd3a4fea7e8103c2113fd2090cdd9552a29ce))
- **data:** Disable XCode for install by default by @kamontat ([649fb9e](https://github.com/kc-workspace/dotfiles/commit/649fb9e029512206925fb282ff7854f25575278f))
- **package:** Add prerequisite dependencies on ubuntu to ensure install will pass by @kamontat ([faa4719](https://github.com/kc-workspace/dotfiles/commit/faa47191e1d84bc68008b1bba2f39ea41b8de526))
- Sync target and source directories by @kamontat ([21341a8](https://github.com/kc-workspace/dotfiles/commit/21341a874543e7519136c485b86c07091efc306f))
- **package:** Update package.yaml to support different types of package manager by @kamontat ([71b04a4](https://github.com/kc-workspace/dotfiles/commit/71b04a431d0cff19dfd480c3c1fc56c13c63e49a))
- Sync target and source directories by @kamontat ([3e7c2c5](https://github.com/kc-workspace/dotfiles/commit/3e7c2c5f31a0fcc51cac3135585947f92c28fecc))
- **starship:** Update commit ahead color from purple to green by @kamontat ([d5d9c1e](https://github.com/kc-workspace/dotfiles/commit/d5d9c1ef44802879d2ce0e7159fa2b6fde39f1dc))
- Sync changes from target directory by @kamontat ([2d703a4](https://github.com/kc-workspace/dotfiles/commit/2d703a4a9a490bad924be9bfd7fb3c8371693c14))
- **core:** Update source state change by @kamontat ([a1877c1](https://github.com/kc-workspace/dotfiles/commit/a1877c16af760f8e038524bbe2f6f0a6e477b229))
- **core:** Update source state change by @kamontat ([0e86f73](https://github.com/kc-workspace/dotfiles/commit/0e86f734df5281f3de91d98ba491889807c1d423))
- **core:** Update source state change by @kamontat ([e3b7d13](https://github.com/kc-workspace/dotfiles/commit/e3b7d13aca3f4befafbcbbb70633ef53f5c8740a))
- **core:** Update source state change by @kamontat ([5481171](https://github.com/kc-workspace/dotfiles/commit/54811710a3b8df3da718af6d3ace0029d4329e6a))
- **core:** Update source state change by @kamontat ([7e12dda](https://github.com/kc-workspace/dotfiles/commit/7e12dda67429f879515af73b70d3be4227b3f8cf))
- **core:** Update source state change by @kamontat ([2c4a738](https://github.com/kc-workspace/dotfiles/commit/2c4a73840a21ca297b89741a2680af2a85319e90))
- **core:** Update source state change by @kamontat ([63e8091](https://github.com/kc-workspace/dotfiles/commit/63e8091938f595553c66a03844ac54a777229c7d))
- **core:** Update source state change by @kamontat ([ddb0d16](https://github.com/kc-workspace/dotfiles/commit/ddb0d16c1a56a7cb4d5dfd383af80a5acff40fc7))
- **core:** Update source state change by @kamontat ([14e4a72](https://github.com/kc-workspace/dotfiles/commit/14e4a72f81177d6af00ccbc410b44e869f6d7c9e))
- **core:** Update source state change by @kamontat ([762754e](https://github.com/kc-workspace/dotfiles/commit/762754ef43b135eacae637d68e721b448bdf392f))
- **core:** Update source state change by @kamontat ([3776d38](https://github.com/kc-workspace/dotfiles/commit/3776d38e315cf1a4586b727090d455f9d61530a6))
- **core:** Update source state change by @kamontat ([2857038](https://github.com/kc-workspace/dotfiles/commit/2857038298a3865aa12759f1f065236e8fe693ea))
- **core:** Update source state change by @kamontat ([84c0ef7](https://github.com/kc-workspace/dotfiles/commit/84c0ef729acea2895d512a7371bd96999bba1471))
- **core:** Update .ssh/config with latest ip/servers by @kamontat ([3ee54bd](https://github.com/kc-workspace/dotfiles/commit/3ee54bdd6f41b4c2c7eb9c1ba6f6b4fb52b02e3c))
- **core:** Update source state change by @kamontat ([93a63e8](https://github.com/kc-workspace/dotfiles/commit/93a63e84b75a7d18258c7b6e0147de9a891fb236))
- **core:** Update source state change by @kamontat ([91a2031](https://github.com/kc-workspace/dotfiles/commit/91a20311c2315d3782353a55bc93d757766ac5fc))
- **core:** Update source state change by @kamontat ([59070a6](https://github.com/kc-workspace/dotfiles/commit/59070a617c0ec0da83b4f14895f1d20ead281c31))
- **core:** Update source state change by @kamontat ([0c37b5a](https://github.com/kc-workspace/dotfiles/commit/0c37b5ac7621e72cc392a9d464b067400867135c))
- **core:** Update source state change by @kamontat ([36d8c04](https://github.com/kc-workspace/dotfiles/commit/36d8c047be32f95887510fc4f843cf4979e270a0))
- **core:** Update source state change by @kamontat ([f18e6f8](https://github.com/kc-workspace/dotfiles/commit/f18e6f83b2f6f2a3161db0a51f2e4f1e16c443f1))
- Delete unused file by @kamontat ([81a8e38](https://github.com/kc-workspace/dotfiles/commit/81a8e387d05ad2ad56147e565c76c9b9ba02a2e2))
- **mise:** Upgrade global mise configuration by @kamontat ([b002724](https://github.com/kc-workspace/dotfiles/commit/b002724cabb3947d630e91dee6066722c425d170))
- Move .chezmoitemplates from root to /home path by @kamontat ([ca4ac28](https://github.com/kc-workspace/dotfiles/commit/ca4ac28db4209b56eb948eb92addccbb6fd38ea9))
- **config:** Migrate .tool-versions to mise.toml and upgrade chezmoi v2.64.0 -> v2.69.1 by @kamontat ([8e8f5e2](https://github.com/kc-workspace/dotfiles/commit/8e8f5e2a43ecd98609bf5e8f7f4ab2c0a78d5b89))
- **core:** Update source state change by @kamontat ([01af2c5](https://github.com/kc-workspace/dotfiles/commit/01af2c58ad9616d5f78eb43a73832944fd2c5db0))
- **core:** Update source state change by @kamontat ([71e6e2c](https://github.com/kc-workspace/dotfiles/commit/71e6e2c7402e8b709dafb9fb9f88a5afa619df6d))

### Fixed

- Add alpine support for apk package management in dependencies by @kamontat ([2a06130](https://github.com/kc-workspace/dotfiles/commit/2a06130abb516110d1693d9ad0772335347899ff))
- Update Dockerfile to clarify dependency installation comments by @kamontat ([d369597](https://github.com/kc-workspace/dotfiles/commit/d3695976dae60c5c40ca6ca91f63f68d692179ca))
- Enable apt autoremove and clean up in Dockerfile by @kamontat ([aa29e0b](https://github.com/kc-workspace/dotfiles/commit/aa29e0b1cae915274090d9e2bed307197ca6cf13))
- Update Dockerfile path handling for Alpine images by @kamontat ([7f469ca](https://github.com/kc-workspace/dotfiles/commit/7f469ca0be04d7bfb97b174d69b97f744f6499c6))
- Change shebang from bash to sh in script templates by @kamontat ([81918f5](https://github.com/kc-workspace/dotfiles/commit/81918f5e483a53a0724e3f26b68fa5b105e9b910))
- History-substring didn't works when zvim is enabled by @kamontat ([c7d157b](https://github.com/kc-workspace/dotfiles/commit/c7d157b084608af4c67b10d8cd183ea73feca265))
- **docker:** Escape brew home within quote in case brew home contains space by @kamontat ([b19194f](https://github.com/kc-workspace/dotfiles/commit/b19194fbc41da6fabddb40227e1856fa26ea9fed))
- **docker:** Tsdata missing TZ env to set up itself by @kamontat ([43271a6](https://github.com/kc-workspace/dotfiles/commit/43271a6e0ba6d94d6509f7b4bfccaff7b928b78c))
- Docker and actions platform must have chezmoi installed by @kamontat ([489366f](https://github.com/kc-workspace/dotfiles/commit/489366f810920acbf3aa7100e9e84ef306cf28c6))
- **zsh:** Autosuggest text should be clear when search history by @kamontat ([0909ca7](https://github.com/kc-workspace/dotfiles/commit/0909ca7806a44433c7ac5b93553e0b8bfa51cf3f))
- **zsh:** Bindkey now works with zsh-vi-mode by @kamontat ([6655088](https://github.com/kc-workspace/dotfiles/commit/6655088d5adc58bf189309010279e84fc3e41077))
- Never add final newline on templates file by @kamontat ([f001d06](https://github.com/kc-workspace/dotfiles/commit/f001d064667f573ecccf53372ed29eb03936c164))
- **package:** When install package, find brew cli from wellknown location since shell is not init yet by @kamontat ([5ba86a3](https://github.com/kc-workspace/dotfiles/commit/5ba86a3552702885c93333387f73421e203a553d))
- **nvim:** Install tree-sitter-cli as required by new lazyvim by @kamontat ([ac102d5](https://github.com/kc-workspace/dotfiles/commit/ac102d56386cb0c3365b2f18510cff4a7fff4b06))
- Install brew should only run when no brew on current system by @kamontat ([84ae1ab](https://github.com/kc-workspace/dotfiles/commit/84ae1ab6003c1b1e4f62d8dcc6ed4d6b8eb6a422))
- **script:** All keys in homebrew packages are optional by @kamontat ([56349cd](https://github.com/kc-workspace/dotfiles/commit/56349cd1dc12ec7deb3b9e6d475863de959db71d))
- Incorrect set currentOs for package resolver by @kamontat ([203eca1](https://github.com/kc-workspace/dotfiles/commit/203eca107ad924318abf1836e76c63ff826aa843))
- **zsh:** Update homebrew set up to support custom directory via HOMEBREW_PREFIX and linuxbrew by @kamontat ([b9e2227](https://github.com/kc-workspace/dotfiles/commit/b9e2227ba9a7bd85c591bc24310266f098553356))
- **package:** Homebrew/bundle have migrated to core and docker to docker-desktop by @kamontat ([4ae2b2d](https://github.com/kc-workspace/dotfiles/commit/4ae2b2de08ad2aeede68b38c3ae9e654843a5c1e))
- Invalid function name in templete by @kamontat ([a09d2ab](https://github.com/kc-workspace/dotfiles/commit/a09d2ab9f3ca13a1ce7a2a1856e4be7c1eb9111b))
- Ignore Documents folders on all os except mac by @kamontat ([3fd9c4b](https://github.com/kc-workspace/dotfiles/commit/3fd9c4bb0cc9a8513686ca4203f07fb4d47c2797))
- **toml:** Correct spacing in KUBECONFIG assignment by @kamontat ([e60b4f7](https://github.com/kc-workspace/dotfiles/commit/e60b4f777031fce4b7f585a4dd286e28dd5466ad))
- **zsh:** Remove unnecessary blank line before ZINIT_HOME setup by @kamontat ([aa825b8](https://github.com/kc-workspace/dotfiles/commit/aa825b834259ba648f8383a309e8b4f6508e4ab7))
- Update workflow ci to latest strict rules by @kamontat ([6e0283a](https://github.com/kc-workspace/dotfiles/commit/6e0283abc3c4e16e4df51177f986483c37294cd9))
- Invalid commit template by @kamontat ([b777ace](https://github.com/kc-workspace/dotfiles/commit/b777ace61d0966c87f6de5af1019596b0497161b))

## [0.4.0](https://github.com/kc-workspace/dotfiles/compare/v0.3.3...v0.4.0) - 2025-08-21

### Changed

- **config:** Add push.autoSetupRemote=true for set up remote on first branch by @kamontat ([c6b3f58](https://github.com/kc-workspace/dotfiles/commit/c6b3f58a33f3eb8720a95e37deb3429fba712bf0))
- **deps:** Upgrade chezmoi from v2.62.6 to v2.64.0 by @kamontat ([8b76372](https://github.com/kc-workspace/dotfiles/commit/8b763722500198ba274382fec6acc4c2dc390661))
- **core:** Update source state change by @kamontat ([6e2eaf8](https://github.com/kc-workspace/dotfiles/commit/6e2eaf81bd2e24979ee06c0202f6e87241db273f))
- **core:** Update source state change by @kamontat ([82832df](https://github.com/kc-workspace/dotfiles/commit/82832dfc0c35393ae5843953f40325f4e6a0f866))
- **core:** Update source state change by @kamontat ([86e30c4](https://github.com/kc-workspace/dotfiles/commit/86e30c4ca71c6d56dc85f5c7fe105c08b2d21486))
- **core:** Update source state change by @kamontat ([09e2b67](https://github.com/kc-workspace/dotfiles/commit/09e2b67ef019575f1d770565aa76b96cff45749d))
- **core:** Update source state change by @kamontat ([1cadb7f](https://github.com/kc-workspace/dotfiles/commit/1cadb7f3feac28d1556232b8f8746768fe330113))
- **core:** Update source state change by @kamontat ([dfa5a41](https://github.com/kc-workspace/dotfiles/commit/dfa5a4175609c83d9a3022dd7416b311b49553d7))

### New Contributors
* @dependabot[bot] made their first contribution in [#20](https://github.com/kc-workspace/dotfiles/pull/20)
## [0.3.3](https://github.com/kc-workspace/dotfiles/compare/v0.3.2...v0.3.3) - 2025-06-22

### Changed

- **package:** Remove hard code package from package.yaml file for mise and only relate on mise.toml config by @kamontat ([e2ade73](https://github.com/kc-workspace/dotfiles/commit/e2ade73128d1c14d1165caf20c687af916fe3fd5))
- Add cosign to brew install by @kamontat ([3e7b97e](https://github.com/kc-workspace/dotfiles/commit/3e7b97eecb98c8d2fd215746a1e66e47c34111c8))
- **deps:** Upgrade chezmoi from v2.56.0 to v2.62.6 by @kamontat ([a7ecbc5](https://github.com/kc-workspace/dotfiles/commit/a7ecbc58f4894d43a01b2ce43bf7fc8b9fa4a3d5))
- **config:** Update zinit when build docker image instead of when run by @kamontat ([9ed2a43](https://github.com/kc-workspace/dotfiles/commit/9ed2a436863913d653099ba9ba97294c9e43c2cd))
- **config:** Use .chezmoiversion instead of hard code version on dockerfile by @kamontat ([d42b614](https://github.com/kc-workspace/dotfiles/commit/d42b614dd44e1870299c039213caecd1e79edeb4))
- **deps:** Upgrade chezmoi version by @kamontat ([7c6014a](https://github.com/kc-workspace/dotfiles/commit/7c6014abbe948fc1919fcf8c6d5784b4eb11251e))
- **core:** Update source state change by @kamontat ([3632c4d](https://github.com/kc-workspace/dotfiles/commit/3632c4dc82fbd73b8c062941e9b046f8d7ab0778))
- **core:** Update source state change by @kamontat ([22a73d0](https://github.com/kc-workspace/dotfiles/commit/22a73d0c11727cf6ad81161592b2991414b2e1bc))
- **core:** Update source state change by @kamontat ([597e3be](https://github.com/kc-workspace/dotfiles/commit/597e3be974b7056925b5246376dc4c306701df70))
- **core:** Update source state change by @kamontat ([a5b7926](https://github.com/kc-workspace/dotfiles/commit/a5b79265b7d1c3e064621c6d5af1f03942287421))
- **core:** Update source state change by @kamontat ([c29c4c1](https://github.com/kc-workspace/dotfiles/commit/c29c4c1779edc8acdf8793914476c63ff799340e))
- **core:** Update source state change by @kamontat ([50907cf](https://github.com/kc-workspace/dotfiles/commit/50907cfe76bd0efd4fa7c20c8748a7d6edbb2994))
- **core:** Update source state change by @kamontat ([2077310](https://github.com/kc-workspace/dotfiles/commit/207731001379f47ac89e27cd7d7f31cf2b3e167e))
- **core:** Update source state change by @kamontat ([ceade45](https://github.com/kc-workspace/dotfiles/commit/ceade45f4969a5817f12d7e3ee1a1408c517977c))
- **core:** Update source state change by @kamontat ([b2f1efc](https://github.com/kc-workspace/dotfiles/commit/b2f1efcb103eba359382a4f69d219ebe2b2f6037))
- **core:** Update source state change by @kamontat ([0183c4f](https://github.com/kc-workspace/dotfiles/commit/0183c4f7a2151202f79b762a511b5c867c368a23))
- **core:** Update source state change by @kamontat ([6f61a82](https://github.com/kc-workspace/dotfiles/commit/6f61a82421448ba68f20058654dee18e55a2ac59))

### Fixed

- **package:** Update builtin packages with mise to latest name by @kamontat ([f4234e9](https://github.com/kc-workspace/dotfiles/commit/f4234e9e2100ecc952ac08cb493cea64022c0033))
- **config:** Reduce docker startup times by install zinit plugins on build time by @kamontat ([b31d47b](https://github.com/kc-workspace/dotfiles/commit/b31d47bcc209c5b44776d4aae22e3acf08604170))
- **config:** Update invalid .chezmoiversion file by @kamontat ([b1aaec3](https://github.com/kc-workspace/dotfiles/commit/b1aaec3157a35f1d846b3b8cc8f8ea2cd4168db3))
- **config:** Wrong dockerfile step by @kamontat ([2bcf114](https://github.com/kc-workspace/dotfiles/commit/2bcf114eeff5729296a7321f078d360a92f5e2b8))

## [0.3.2](https://github.com/kc-workspace/dotfiles/compare/v0.3.1...v0.3.2) - 2025-06-11

### Changed

- **core:** Update source state change by @kamontat ([a2578f3](https://github.com/kc-workspace/dotfiles/commit/a2578f31c5b1a13bad1b6795817ce40d5b20cfe4))
- **core:** Update source state change by @kamontat ([69affb8](https://github.com/kc-workspace/dotfiles/commit/69affb8881545e22cec5aa37b79943adfd101253))
- **core:** Update source state change by @kamontat ([37017e1](https://github.com/kc-workspace/dotfiles/commit/37017e1fb48f14dc20182ee612713248a91bf30c))
- **core:** Update source state change by @kamontat ([fbcece9](https://github.com/kc-workspace/dotfiles/commit/fbcece9e69ef8938284832f4e797aacc8c4356ec))
- **core:** Update source state change by @kamontat ([abde7a9](https://github.com/kc-workspace/dotfiles/commit/abde7a91bc9253022c4a076e7e3a7bfa0374b1c5))
- **core:** Update source state change by @kamontat ([cef4323](https://github.com/kc-workspace/dotfiles/commit/cef4323752f5b4bfd4739534b1082139f0cd37f9))
- **core:** Update source state change by @kamontat ([da6d90f](https://github.com/kc-workspace/dotfiles/commit/da6d90fda5dfe04fee3b5eba70ee25e0e3cdf77c))
- **core:** Update source state change by @kamontat ([a1520c5](https://github.com/kc-workspace/dotfiles/commit/a1520c5f1ac282db7afea7a9b0baa90c65b6678a))
- **core:** Update source state change by @kamontat ([8466fb8](https://github.com/kc-workspace/dotfiles/commit/8466fb85e4a4279747b8c85639f00cd66cfaa71b))
- **core:** Update source state change by @kamontat ([5cbf915](https://github.com/kc-workspace/dotfiles/commit/5cbf9152420a9a9f19c2387474f596186ea42791))
- **core:** Update source state change by @kamontat ([4ea8869](https://github.com/kc-workspace/dotfiles/commit/4ea8869cf79a9d87cdc55bb7e80d9d1ccd6fa4b4))
- **core:** Update source state change by @kamontat ([812b58a](https://github.com/kc-workspace/dotfiles/commit/812b58ae60222d1d78021ec7b4beb6c7fb79381d))
- **core:** Update source state change by @kamontat ([e7426f1](https://github.com/kc-workspace/dotfiles/commit/e7426f1f221d736aeecee10899e3fb1e1b420511))
- **core:** Update source state change by @kamontat ([d50392a](https://github.com/kc-workspace/dotfiles/commit/d50392a5011ab464d800781d39f5e152c698df55))
- **core:** Update source state change by @kamontat ([3c1af7f](https://github.com/kc-workspace/dotfiles/commit/3c1af7f0c86d0c37584598b7d5e46032338e0af2))
- **core:** Update source state change by @kamontat ([644b536](https://github.com/kc-workspace/dotfiles/commit/644b536d03d90c0793edf48bd728dad5548d4aeb))
- **core:** Update source state change by @kamontat ([baf4187](https://github.com/kc-workspace/dotfiles/commit/baf41878b8753a49ef40e28f0e0d45f2c428e515))
- **core:** Update source state change by @kamontat ([f913479](https://github.com/kc-workspace/dotfiles/commit/f913479a70e69bb284d5ee7f5be3f17ee563c9a7))
- **core:** Update source state change by @kamontat ([87baa30](https://github.com/kc-workspace/dotfiles/commit/87baa30e83a380c056891e62d3193257b07a5155))
- Add more dependencies on brew packages by @kamontat ([3611904](https://github.com/kc-workspace/dotfiles/commit/361190405538fc853c02a5e61274d9120b52d272))
- **core:** Update source state change by @kamontat ([e08585e](https://github.com/kc-workspace/dotfiles/commit/e08585ec76871659a587d0a11451970ec5155187))
- **core:** Update source state change by @kamontat ([1528f85](https://github.com/kc-workspace/dotfiles/commit/1528f8501e50ec25bdd1f859d0e22f965e99f81a))
- **core:** Update source state change by @kamontat ([348452a](https://github.com/kc-workspace/dotfiles/commit/348452a42d2d74adf9f2cab3a7bb5f3182a3ce9c))
- **core:** Update source state change by @kamontat ([7b924fd](https://github.com/kc-workspace/dotfiles/commit/7b924fd8611136b5fd1bfc419cd68868d8dc7973))
- **core:** Update source state change by @kamontat ([988ab49](https://github.com/kc-workspace/dotfiles/commit/988ab49a6380e40260a63b6cc699573808b83608))
- **core:** Update source state change by @kamontat ([a665294](https://github.com/kc-workspace/dotfiles/commit/a665294470a66b7aaf7e7908acb5bda69132f338))
- **core:** Update source state change by @kamontat ([a8148ec](https://github.com/kc-workspace/dotfiles/commit/a8148ec09d5b94480bb9d1e20b055389ac0bab06))
- **core:** Update source state change by @kamontat ([5fdf8fd](https://github.com/kc-workspace/dotfiles/commit/5fdf8fd8b98e76a876cba5186b04f30e4d951bc4))
- **core:** Update source state change by @kamontat ([2afa5e6](https://github.com/kc-workspace/dotfiles/commit/2afa5e6e290c4ff3917adcea20a59049e730a9c4))
- **core:** Update source state change by @kamontat ([05d95ae](https://github.com/kc-workspace/dotfiles/commit/05d95ae70ea8615b35066062b7d3c2caa79c058e))
- **core:** Update source state change by @kamontat ([40155ba](https://github.com/kc-workspace/dotfiles/commit/40155ba9d9b8bb3cc6674dad678f958395ea6333))
- **mac:** Add chatgpt and claude apps by @kamontat ([81a517a](https://github.com/kc-workspace/dotfiles/commit/81a517a0482e027aae835529c4dca56581fac988))
- **zsh:** Add more kube & helm alias by @kamontat ([11f2837](https://github.com/kc-workspace/dotfiles/commit/11f28376c409998be1f864160e02c9065cf412aa))
- **core:** Update source state change by @kamontat ([c704dbe](https://github.com/kc-workspace/dotfiles/commit/c704dbe7a64e215c08c7f03ac890882ccad60c9c))

### Fixed

- **config:** Gitconfig includeIf must contains trailling slash by @kamontat ([c4d4b05](https://github.com/kc-workspace/dotfiles/commit/c4d4b056c3ed9f72db6eb50009d76a33d1994bdb))
- **wezterm:** Increase opacity of background to avoid missing text by @kamontat ([b84a3aa](https://github.com/kc-workspace/dotfiles/commit/b84a3aad92d065c0bd2a0a8a0c818d5d3b308dd0))

## [0.3.1](https://github.com/kc-workspace/dotfiles/compare/v0.3.0...v0.3.1) - 2024-12-24

### Fixed

- Remove deployment flow for linux/arm/v7 by @kamontat ([040a191](https://github.com/kc-workspace/dotfiles/commit/040a191f70efd940e4b6e5a1a9f2c3ea9936332d))

## [0.3.0](https://github.com/kc-workspace/dotfiles/compare/v0.2.1...v0.3.0) - 2024-12-24

### Added

- **script:** Add setup-*.sh and cleanup-*.sh to initiate chezmoi with secrets by @kamontat ([4959ce8](https://github.com/kc-workspace/dotfiles/commit/4959ce8c34dce6e4f92e97f313eda3f89f72dbf5))
- **docker:** Chezmoi didn't everything when build docker (except encrypted files) by @kamontat ([7294f37](https://github.com/kc-workspace/dotfiles/commit/7294f3753d1048ccbd905567141007b418e28d03))
- **zsh:** Update command mapping and minor changes by @kamontat ([7142a2e](https://github.com/kc-workspace/dotfiles/commit/7142a2ed5d4a20779723151347d2ae7f65556e66))
- **chezmoi:** Add completion by @kamontat ([6b08ab0](https://github.com/kc-workspace/dotfiles/commit/6b08ab07bd19690b1a8326356203d213dc8f038d))
- Support mise completions by @kamontat ([68624e6](https://github.com/kc-workspace/dotfiles/commit/68624e6a1218afee7c687c30c6e9752c0180ba55))

### Changed

- **zsh:** Use alias-tips instead of alias-finder by @kamontat ([db8bb55](https://github.com/kc-workspace/dotfiles/commit/db8bb55b4fa3e93b5c77dc0fc758ba25b086fa1c))
- **script:** Run verify script on setup as well by @kamontat ([1e1e3c6](https://github.com/kc-workspace/dotfiles/commit/1e1e3c6951410071474246f4e090a4a521cdb8ed))
- **script:** Change custom scripts to prefix with kdf-* and update documents by @kamontat ([64f192a](https://github.com/kc-workspace/dotfiles/commit/64f192acddd5a0dc5ed2c6231c3c80d64353f9a3))
- **docker:** Remove 1password-cli install from apt, and use mise to install instead by @kamontat ([165d738](https://github.com/kc-workspace/dotfiles/commit/165d7384dcbf2f5464991b8cf46ee0e318e8f088))
- **docker:** Increase mise github api rate-limit by send token from runner by @kamontat ([55c48a9](https://github.com/kc-workspace/dotfiles/commit/55c48a9a1ef3010c5d022ff25f1ac94d9e028bde))
- **core:** Update source state change by @kamontat ([7ef9e10](https://github.com/kc-workspace/dotfiles/commit/7ef9e1021dad8d359745d3483c6c658b164f4443))
- **zsh:** Improve config by @kamontat ([c7315ae](https://github.com/kc-workspace/dotfiles/commit/c7315aee8f61ab6d1607f678300f98c86c90d2f0))
- **mise:** Move mise initiate tools to packages by @kamontat ([f7d0d31](https://github.com/kc-workspace/dotfiles/commit/f7d0d316ced69758cdc4dfd4a1e9b10a724bef87))
- **zsh:** Move zsh setup from zprofile to .config/zsh/*.zsh by @kamontat ([5ff80ee](https://github.com/kc-workspace/dotfiles/commit/5ff80ee720ed75a1659a647bde9edee1e38afa1d))
- **docker:** Reduce build times but caching some linux dependencies early on the steps by @kamontat ([bd4e614](https://github.com/kc-workspace/dotfiles/commit/bd4e6142addd3ee80ec7307eecfd106a9c385b52))
- Remove needs for github token when install mise because no rate limit should hit by @kamontat ([24444e5](https://github.com/kc-workspace/dotfiles/commit/24444e591007d272eaf06d9bd1674c45d3266e70))
- **script:** Support check the result within setup command by @kamontat ([c48b106](https://github.com/kc-workspace/dotfiles/commit/c48b106ec81cecfbbe9f335b2df7527a6fad8035))
- Update lsd config by @kamontat ([7bc4c36](https://github.com/kc-workspace/dotfiles/commit/7bc4c363fbb5ffb4f7747be90764b8decb1e0ea0))
- **zsh:** Completion will be case-insensitive by @kamontat ([72d9784](https://github.com/kc-workspace/dotfiles/commit/72d9784653f00cad214467527fac14c422247712))
- **zsh:** Exp with completion settings by @kamontat ([9cc7c05](https://github.com/kc-workspace/dotfiles/commit/9cc7c05c9028157c3b1085ffd2c874b2b6cf9377))
- **zsh:** Update zsh alias by @kamontat ([ddda985](https://github.com/kc-workspace/dotfiles/commit/ddda98510bb3b6cce4091ef6aa255adce1e62331))
- **core:** Update source state change by @kamontat ([ed73719](https://github.com/kc-workspace/dotfiles/commit/ed73719217167616a72d574068aa3496304d56f6))
- **core:** Update source state change by @kamontat ([cf0fbca](https://github.com/kc-workspace/dotfiles/commit/cf0fbcaeb00205ca929168e746130f87da6365a9))
- **core:** Update source state change by @kamontat ([29ec050](https://github.com/kc-workspace/dotfiles/commit/29ec0506d33fbd811b6a11a8a7b84726bd4fa1f7))
- **zsh:** Add v as nvim and zis, zit for zinit by @kamontat ([edf0671](https://github.com/kc-workspace/dotfiles/commit/edf0671fdb5d17a2f948603e97aff67383551c12))
- **zsh:** Move zshrc configs by @kamontat ([85defbc](https://github.com/kc-workspace/dotfiles/commit/85defbc612f448744a3c980f3b1cc23c1628c699))
- Move zsh tools from mise to zinit in zshrc file by @kamontat ([7e58e3d](https://github.com/kc-workspace/dotfiles/commit/7e58e3d7f91ee6536ce62f99d0e02af863bbeebe))
- **mise:** Move most tool-versions to config.toml instead by @kamontat ([eae31b2](https://github.com/kc-workspace/dotfiles/commit/eae31b2acdc40ce305606f7622a62cbacf44591c))
- Update macos options key by @kamontat ([c220c5b](https://github.com/kc-workspace/dotfiles/commit/c220c5b82154eb8e95461518226c5c1e37830238))
- **core:** Update source state change by @kamontat ([4cde96a](https://github.com/kc-workspace/dotfiles/commit/4cde96ae304d90368ea7fb305e4af54746d805f3))
- **core:** Update source state change by @kamontat ([baddbcf](https://github.com/kc-workspace/dotfiles/commit/baddbcf7ff3013a2b1019d1f4ba0bedad49afe5d))
- **core:** Update source state change by @kamontat ([8caebc7](https://github.com/kc-workspace/dotfiles/commit/8caebc751b4e230b986b93451cf4c57c52445937))
- **core:** Update source state change by @kamontat ([0549b8f](https://github.com/kc-workspace/dotfiles/commit/0549b8f1a2e6bb78994635b030d273b5118605df))
- **core:** Update source state change by @kamontat ([58d9701](https://github.com/kc-workspace/dotfiles/commit/58d97010735cb323d739191b55a715ea586eef72))
- **core:** Update source state change by @kamontat ([fd6ab97](https://github.com/kc-workspace/dotfiles/commit/fd6ab97cf2de1af297ffe38416a7b54ded968ee6))
- **core:** Update source state change by @kamontat ([83c70ff](https://github.com/kc-workspace/dotfiles/commit/83c70ffe3d4e3d78b63605bf3c0383843d0e9fac))
- **core:** Update source state change by @kamontat ([8b4e521](https://github.com/kc-workspace/dotfiles/commit/8b4e521102a6dba48b613c30aa468f7c2f5666a9))
- **core:** Update source state change by @kamontat ([d8274c1](https://github.com/kc-workspace/dotfiles/commit/d8274c14097d0c1af377c87e1bc92a44ac39b0a2))
- **core:** Update source state change by @kamontat ([e981c3b](https://github.com/kc-workspace/dotfiles/commit/e981c3bb49c2557d5d75f00702816c60193e9836))
- **core:** Update source state change by @kamontat ([da3ebd1](https://github.com/kc-workspace/dotfiles/commit/da3ebd16ba86c3b23a6d80346ba70adcf335af73))
- **core:** Update source state change by @kamontat ([131b65b](https://github.com/kc-workspace/dotfiles/commit/131b65be8c1c0bd08b7fef1fed417996238c9213))
- **core:** Update source state change by @kamontat ([65c0b08](https://github.com/kc-workspace/dotfiles/commit/65c0b082edb7f81180349062c1d87829cdc78cc8))
- **core:** Update source state change by @kamontat ([b209602](https://github.com/kc-workspace/dotfiles/commit/b2096024c896565227069f06017e655208b6deee))
- **core:** Update source state change by @kamontat ([2a8da53](https://github.com/kc-workspace/dotfiles/commit/2a8da5343b74d69a6435fe7566a120e0429f0634))
- **core:** Update source state change by @kamontat ([5820f67](https://github.com/kc-workspace/dotfiles/commit/5820f67d9aabb4a436ea9378d3d09d0a0dc08cd6))
- **core:** Update source state change by @kamontat ([c19357b](https://github.com/kc-workspace/dotfiles/commit/c19357b730a3cc5fa3f1c8e1d94679491746782c))
- **core:** Update source state change by @kamontat ([74e1466](https://github.com/kc-workspace/dotfiles/commit/74e1466a0d4e4461e26aaaf4ffeb15a7dbcbb629))
- **packages:** Move terminal from warp to alacritty by @kamontat ([f6504b4](https://github.com/kc-workspace/dotfiles/commit/f6504b4d68acc5355a479e82703dc61e0c75bcf4))
- **core:** Update source state change by @kamontat ([cf5cfaa](https://github.com/kc-workspace/dotfiles/commit/cf5cfaacf627fcd46712b2bfcf812d8dc6432fdc))
- **core:** Update source state change by @kamontat ([bbd4e19](https://github.com/kc-workspace/dotfiles/commit/bbd4e191b7290a7af780ad48e1ab1cbd30560d79))
- **core:** Update source state change by @kamontat ([6211ffa](https://github.com/kc-workspace/dotfiles/commit/6211ffac7ae9749991783ae8bb7d0c211373fb94))
- **core:** Update source state change by @kamontat ([228bea0](https://github.com/kc-workspace/dotfiles/commit/228bea0cd5ac95a678d43aafe59761cdb42d321f))
- **core:** Update source state change by @kamontat ([64387b4](https://github.com/kc-workspace/dotfiles/commit/64387b476ec975a64607bf475247832b4c61f4e4))
- **core:** Update source state change by @kamontat ([7ef0fe0](https://github.com/kc-workspace/dotfiles/commit/7ef0fe0aad0914c75239fa1bba13aa0be96137d6))
- **core:** Update source state change by @kamontat ([56c2de3](https://github.com/kc-workspace/dotfiles/commit/56c2de33937d1661025d9b30f7981e59130d2430))
- **packages:** Add mac app store and jetbrains toolbox supports by @kamontat ([7582955](https://github.com/kc-workspace/dotfiles/commit/7582955313b8d1ff53e3bdaf6d7611cdd0ab5ab7))
- **core:** Update source state change by @kamontat ([12bdc93](https://github.com/kc-workspace/dotfiles/commit/12bdc933750dbf70f59845503e99c8f9d27688db))
- **core:** Update source state change by @kamontat ([3f75b7a](https://github.com/kc-workspace/dotfiles/commit/3f75b7a2795f743c3294accd912aa2041b2057bf))
- **core:** Update source state change by @kamontat ([960ad4a](https://github.com/kc-workspace/dotfiles/commit/960ad4ae5dbaa832ed660f65038e0c0b7543ab40))
- **core:** Update source state change by @kamontat ([2702a62](https://github.com/kc-workspace/dotfiles/commit/2702a6248e32e7b0fc395497b7b4d6f9f2019203))
- **core:** Update source state change by @kamontat ([a4fd6e9](https://github.com/kc-workspace/dotfiles/commit/a4fd6e93e85cba0d20d8fc27eecd6e1caed8fdee))
- **core:** Update source state change by @kamontat ([2aeffdb](https://github.com/kc-workspace/dotfiles/commit/2aeffdb784af382525e1637a95e64034c9952e37))
- **core:** Update source state change by @kamontat ([c36fe19](https://github.com/kc-workspace/dotfiles/commit/c36fe19e45d760fa5768e1e3905ce1134f4e7140))
- **core:** Update source state change by @kamontat ([ada4e75](https://github.com/kc-workspace/dotfiles/commit/ada4e75929f2625e09e23229083fa3d89b305144))
- **core:** Update source state change by @kamontat ([b3aba4b](https://github.com/kc-workspace/dotfiles/commit/b3aba4b9e810893d51093942798ee64d635aad8b))
- **core:** Update source state change by @kamontat ([735a093](https://github.com/kc-workspace/dotfiles/commit/735a093efaf06590f9d98c70001a5349e6aa7b5e))
- **core:** Update source state change by @kamontat ([4881595](https://github.com/kc-workspace/dotfiles/commit/48815952118cbcd73bd846c3206a2280f9f63854))
- **core:** Update source state change by @kamontat ([d8ae6c6](https://github.com/kc-workspace/dotfiles/commit/d8ae6c6b389bf33d495457ff9e4f3a2a2964b915))
- **core:** Update source state change by @kamontat ([32ee561](https://github.com/kc-workspace/dotfiles/commit/32ee561b6c24c6c939dc2cdcd6d947e06689ba31))
- **core:** Update source state change by @kamontat ([b268598](https://github.com/kc-workspace/dotfiles/commit/b268598cbcb3c562ab6042d729f07397e68a1d80))
- **core:** Update source state change by @kamontat ([c079dc2](https://github.com/kc-workspace/dotfiles/commit/c079dc243f5a559b039e7da6380170116a7d5a0f))
- **core:** Update source state change by @kamontat ([9fcf78c](https://github.com/kc-workspace/dotfiles/commit/9fcf78c7533b283044cd94f55c3ac03280674b7e))
- **core:** Update source state change by @kamontat ([20477fe](https://github.com/kc-workspace/dotfiles/commit/20477fe5a5b3b8b3f19489a6e50f4795e5e5b17a))
- **core:** Update source state change by @kamontat ([d977e67](https://github.com/kc-workspace/dotfiles/commit/d977e679efd04dddd687289f1395d79710de87b5))
- **core:** Update source state change by @kamontat ([3b11e9e](https://github.com/kc-workspace/dotfiles/commit/3b11e9e153969d01d0cb4feea80f4a941d5a0a8e))
- **core:** Update source state change by @kamontat ([df7c55c](https://github.com/kc-workspace/dotfiles/commit/df7c55ce5e403d4b8966c233ee9527ede06cb8ef))
- **core:** Update source state change by @kamontat ([6abc6da](https://github.com/kc-workspace/dotfiles/commit/6abc6dad0ce19ba0056a079ece2983a2a588991b))
- **core:** Update source state change by @kamontat ([b7dde24](https://github.com/kc-workspace/dotfiles/commit/b7dde2448a1d193170476bf60921998590077536))
- **core:** Update source state change by @kamontat ([a3ad532](https://github.com/kc-workspace/dotfiles/commit/a3ad532c15871ba64ea985cb76abed60c8c53a3f))
- Update tool-versions by @kamontat ([1a33fef](https://github.com/kc-workspace/dotfiles/commit/1a33fefb77cb5c9d6dc8d0016f04bfb32a8052c0))
- **core:** Update source state change by @kamontat ([6db6470](https://github.com/kc-workspace/dotfiles/commit/6db64701e871ae88eb7f44d6cd1df17d5bc7b4fd))
- **core:** Update source state change by @kamontat ([7940205](https://github.com/kc-workspace/dotfiles/commit/7940205995ec659560b93af81784e3084d7e907f))

### Fixed

- **script:** Merge conflict cause mise activate to be removed by @kamontat ([04f1164](https://github.com/kc-workspace/dotfiles/commit/04f116428116d7c39c53a136752c3b58cdfd6c2d))
- **docker:** Properly set up locale by @kamontat ([2fa24d4](https://github.com/kc-workspace/dotfiles/commit/2fa24d4ef116db75f587fe16fd57e879c3ecf56e))
- **script:** Install gh, op, and jq for setup-secrets.sh by @kamontat ([3ece8a5](https://github.com/kc-workspace/dotfiles/commit/3ece8a52f8faa7e7f4e79ed1b654bd22a536060b))
- **docker:** Update document and improve github token passing to docker build by @kamontat ([62fc7aa](https://github.com/kc-workspace/dotfiles/commit/62fc7aac5d2331d35de5e5beb9dbaff26680bfa7))
- History didn't works as expected with substring and atuin plugins by @kamontat ([af40091](https://github.com/kc-workspace/dotfiles/commit/af40091a7ebc4f978a63e109e317f3e4a8386533))
- **script:** Reuse GITHUB_TOKEN env if existed by @kamontat ([333f676](https://github.com/kc-workspace/dotfiles/commit/333f67656a79128312fee1c260d9c76203230453))
- **zsh:** Zinit update didn't download plugins listed on zshrc by @kamontat ([b101c0b](https://github.com/kc-workspace/dotfiles/commit/b101c0bede5eb22d88e104dbb3d71ab1c284b400))
- **docker:** Chezmoi --purge-binary needs --force to always say yes when prompt by @kamontat ([d3bf96c](https://github.com/kc-workspace/dotfiles/commit/d3bf96c20a0f24cfaca6640c5b6525f4c53ca380))
- Improve run scripts by @kamontat ([2c18fdf](https://github.com/kc-workspace/dotfiles/commit/2c18fdfb897119e5852c0479b97a1762154eaac2))
- **script:** Mise didn't install package because wrong initiate variable by @kamontat ([fa5009a](https://github.com/kc-workspace/dotfiles/commit/fa5009a5cda158bce1742bbc9e15604e2ab5c30b))
- **zsh:** Change alias r => c (for clear) and c => p (for bat) by @kamontat ([5291246](https://github.com/kc-workspace/dotfiles/commit/5291246870d035142b51b0b8f3e0ef50b97bb496))
- Move check to setup script so it works on github actions by @kamontat ([43ad410](https://github.com/kc-workspace/dotfiles/commit/43ad410e23e00817fdf5a097a8dade8507b80de1))
- **zsh:** Brew must not run on turbo mode by @kamontat ([f4c5889](https://github.com/kc-workspace/dotfiles/commit/f4c58898bbab6786cdce52201a6d27d5d24edc6a))
- **tool:** Reduce number of tools in default mise by @kamontat ([3e4d05e](https://github.com/kc-workspace/dotfiles/commit/3e4d05ed39ef071afb0b0a6f5fa452a523e7db86))
- **mise:** Disable nvim on linux/arm64 machine by @kamontat ([f7a7703](https://github.com/kc-workspace/dotfiles/commit/f7a7703b1a2854bf0005f31398d856f6ad174bd6))
- **script:** Use script to install mise instead of externals install file to avoid persist install script locally by @kamontat ([eeeabf3](https://github.com/kc-workspace/dotfiles/commit/eeeabf3bcbe1b3dd4ecd463ef7af29004595f23b))

## [0.2.1](https://github.com/kc-workspace/dotfiles/compare/v0.2.0...v0.2.1) - 2024-12-17

### Changed

- **script:** Update mise if existed by @kamontat ([5f20995](https://github.com/kc-workspace/dotfiles/commit/5f20995a9c7aca0035b8be1214a5a527cea8f80e))
- **mise:** Clean install script after installed by @kamontat ([a16825b](https://github.com/kc-workspace/dotfiles/commit/a16825b85a49bd0e9647e6702ee346fedbc58d37))
- **config:** Refactor .tool-versions file by @kamontat ([8f67197](https://github.com/kc-workspace/dotfiles/commit/8f67197639736ac2e3372c0e13cfb996f4097ca6))
- **core:** Update source state change by @kamontat ([7103cc0](https://github.com/kc-workspace/dotfiles/commit/7103cc0fe2f1dfdc47f085b44dda1118606f169e))
- **core:** Update source state change by @kamontat ([9ef27a2](https://github.com/kc-workspace/dotfiles/commit/9ef27a2248a728c46dfdd5d55ba90bde5af36f35))
- **core:** Update source state change by @kamontat ([2420631](https://github.com/kc-workspace/dotfiles/commit/242063193d8931b24f3ac5d160e6f672b60e174e))
- **core:** Update source state change by @kamontat ([176b246](https://github.com/kc-workspace/dotfiles/commit/176b2467aee480aadf88d57884b725b86905640e))
- **config:** Add sort number to run scripts by @kamontat ([b6220ea](https://github.com/kc-workspace/dotfiles/commit/b6220eac5dee39cf7e649028513e51a80a40c196))
- **config:** Mise will autoinstall when command not found by @kamontat ([5cb5f47](https://github.com/kc-workspace/dotfiles/commit/5cb5f47993956113ae17c2a9c4f82dc74313b9d9))
- **core:** Update source state change by @kamontat ([56fde08](https://github.com/kc-workspace/dotfiles/commit/56fde08be75de9011d9dcb61c60aa21e71d3ae58))
- **core:** Update source state change by @kamontat ([369bf4d](https://github.com/kc-workspace/dotfiles/commit/369bf4d0af895711eca081e2de8ec5ac4da31762))
- **docker:** Python3 should be install be mise by @kamontat ([3ad657f](https://github.com/kc-workspace/dotfiles/commit/3ad657faf7d803140d7ce56170d8d299a76b1994))
- **core:** Update source state change by @kamontat ([20a609d](https://github.com/kc-workspace/dotfiles/commit/20a609d942b1c5cd35e7bd2b0052b5ea0ff38f9f))
- **core:** Update source state change by @kamontat ([a271df3](https://github.com/kc-workspace/dotfiles/commit/a271df3fc3c811f67a236bd4b498358467b79eef))

### Fixed

- Install script cannot remove otherwise, chezmoi will report mismatches by @kamontat ([af80b04](https://github.com/kc-workspace/dotfiles/commit/af80b04305fcc01854a4c287f007a5d32b41fa97))
- **script:** Add apt clean after finish by @kamontat ([a99255f](https://github.com/kc-workspace/dotfiles/commit/a99255f803c0b0f971caee48b7dd4b8e4a7d2c2e))
- Missing required package in Linux by @kamontat ([03d11f8](https://github.com/kc-workspace/dotfiles/commit/03d11f87b875545283449392e3fde51e197c52cf))
- **script:** Ignore error when doctor failed by @kamontat ([2a157ff](https://github.com/kc-workspace/dotfiles/commit/2a157ffed252b209242cb77ad552964797836214))
- **script:** Add mise doctor and add more tools when run minimal mode by @kamontat ([bd57445](https://github.com/kc-workspace/dotfiles/commit/bd57445521eef48e4767e4eea94a3cad584ed4de))
- **mise:** Invalid mise config and remove `env._.python.venv` by @kamontat ([bea6ce4](https://github.com/kc-workspace/dotfiles/commit/bea6ce4e2f893eae153774d196f2468d176e6b43))
- **docker:** Reduce based docker image a little bit by @kamontat ([a24feb7](https://github.com/kc-workspace/dotfiles/commit/a24feb7b5c32d296d6009e9b9edac77bae6b16d7))
- Migrate asdf to mise 2 by @kamontat ([e6e9b22](https://github.com/kc-workspace/dotfiles/commit/e6e9b225f1ab444ba8696f0125ea3c904849055a))
- Migrate asdf to mise by @kamontat ([637266a](https://github.com/kc-workspace/dotfiles/commit/637266af7b92737afc890ca9c5754752dce6395e))
- Use template instead by @kamontat ([110bbff](https://github.com/kc-workspace/dotfiles/commit/110bbff69cd5e3ad55ea69b2545919803b4788cb))

## [0.2.0](https://github.com/kc-workspace/dotfiles/compare/v0.1.0...v0.2.0) - 2024-12-11

### Added

- Add asdf with plugins by @kamontat ([3845bb2](https://github.com/kc-workspace/dotfiles/commit/3845bb2d60e8475f7c3987400d70622e2249332a))
- Add asdf installation as well by @kamontat ([673bb2b](https://github.com/kc-workspace/dotfiles/commit/673bb2b53c66e089ec342edadce554f429335b70))
- Install zinit when start apply by @kamontat ([f40193a](https://github.com/kc-workspace/dotfiles/commit/f40193a5216e388e5dd57357c972d221314634ee))
- **script:** Improve entrypoint scripts to support minimal docker image and optional 1password gpg by @kamontat ([2674dda](https://github.com/kc-workspace/dotfiles/commit/2674dda296edef6289db6b276a26674ef62699cd))
- Add docker minimal that remove encrypted file from chezmoi by @kamontat ([b0fef33](https://github.com/kc-workspace/dotfiles/commit/b0fef33bfd75231333b53fdf496dfda479e01ed1))
- Upgrade docker file and entrypoint to support gpg from 1password by @kamontat ([b9bce42](https://github.com/kc-workspace/dotfiles/commit/b9bce42998c9d320e504c2d258661cb75c228f56))

### Changed

- **script:** Quiet import gpg key by @kamontat ([c2086e2](https://github.com/kc-workspace/dotfiles/commit/c2086e23698bb147f582c3ab063f4976dbd308e2))
- **core:** Update source state change by @kamontat ([1dd6862](https://github.com/kc-workspace/dotfiles/commit/1dd6862e3c5779c47380645ffdf4a283b681dbf8))
- **core:** Update source state change by @kamontat ([d1cd2df](https://github.com/kc-workspace/dotfiles/commit/d1cd2dfde083482a413b9fe7ca5fdb3390a8ce56))
- **docker:** Improve image but significately increase docker image size (~300MB to ~600MB) by @kamontat ([d9cb939](https://github.com/kc-workspace/dotfiles/commit/d9cb939f51a33cfca0c7c6661be9057d1d7b99ea))
- Update zinit git repository path from ~/.zinit to ~/.local/share/zinit/zinit.git by @kamontat ([6f5fcb8](https://github.com/kc-workspace/dotfiles/commit/6f5fcb831354d1bbc2cf1bd5e4f568bf9e102e0a))
- **core:** Update source state change by @kamontat ([2c3ae18](https://github.com/kc-workspace/dotfiles/commit/2c3ae18772836e2ad4cd14962077d7e84b4e271c))
- **core:** Update source state change by @kamontat ([a1c60ae](https://github.com/kc-workspace/dotfiles/commit/a1c60aeddfe013dddcd2e45aaeef3d0a9b8fea47))
- **docker:** Add vim by @kamontat ([dd2bfe6](https://github.com/kc-workspace/dotfiles/commit/dd2bfe61627a549799b83c9105501d8676e36994))
- **script:** Remove gpg private key after decrypt file by @kamontat ([23b2128](https://github.com/kc-workspace/dotfiles/commit/23b212863cbd42f3209eb18abbf5154e653adbcf))
- Update dockerfile with new sudo rules by @kamontat ([35550cc](https://github.com/kc-workspace/dotfiles/commit/35550cc72f9ba05762d60caf0e1a73a5560e3d92))
- **config:** 1password will support service account in docker image by @kamontat ([c5737f4](https://github.com/kc-workspace/dotfiles/commit/c5737f41f1672894ff3695fde4d14e1c1f047d74))
- **core:** Update source state change by @kamontat ([eb70347](https://github.com/kc-workspace/dotfiles/commit/eb703479cfa6962559ef92ea5730b835cdcf87df))

### Fixed

- Add apt install zsh when run scripts before everything else by @kamontat ([ab6dd31](https://github.com/kc-workspace/dotfiles/commit/ab6dd311ce75e0b149aadf16b7359d9a69ec9e6e))
- Do not upgrade dependencies on github actions by @kamontat ([a28d485](https://github.com/kc-workspace/dotfiles/commit/a28d4856a2b193fbb0380bd5a0a7828a98a1e52a))
- Move data directory inside root directory by @kamontat ([b7abff7](https://github.com/kc-workspace/dotfiles/commit/b7abff7bb3618a0a8e7327021ad503e999a28e4c))
- Move CHEZMOI_ARGUMENTS from dockerfile to *.sh script by @kamontat ([9022693](https://github.com/kc-workspace/dotfiles/commit/90226938d393efd8e1dda7556dca33c8f0520e9e))

## [0.1.0](https://github.com/kc-workspace/dotfiles/compare/v0.0.1...v0.1.0) - 2024-12-09

### Added

- Cancel previous github actions when new publish or release trigger by @kamontat in [#5](https://github.com/kc-workspace/dotfiles/pull/5)

### Changed

- Update dockerfile to usable by @kamontat ([6b548a3](https://github.com/kc-workspace/dotfiles/commit/6b548a30135fa58d2e239f29053797fe4011b535))

### Fixed

- Change directory owner when copy to docker by @kamontat ([e1d867f](https://github.com/kc-workspace/dotfiles/commit/e1d867f0b83e3347da8a9930a52792d296dc17d1))
- Remove legacy env syntax in dockerfile by @kamontat in [#6](https://github.com/kc-workspace/dotfiles/pull/6)
- Update deprecate dockerfile by @kamontat ([1e1da06](https://github.com/kc-workspace/dotfiles/commit/1e1da060783cbb1a89be1307af9f0de2bdcc4ce9))
- Update docker to remove legacy features by @kamontat ([77dd725](https://github.com/kc-workspace/dotfiles/commit/77dd725bfadc50e06083499bc06ebfb6c9b6c8dd))

## [0.0.1] - 2024-12-09

### Added

- Add release-please by @kamontat ([fe82181](https://github.com/kc-workspace/dotfiles/commit/fe821819d182704489ec714650c3a4a4c399a32e))
- **zsh:** Initiate .zshrc by @kamontat ([3bceba5](https://github.com/kc-workspace/dotfiles/commit/3bceba58b0b2fc63fc7a47629b733424e18b7d30))

### Changed

- **core:** Update source state change by @kamontat ([d46072f](https://github.com/kc-workspace/dotfiles/commit/d46072fe23cd14d4877a9fd26c9e27dc008f63b6))
- **core:** Update source state change by @kamontat ([8c0d9ca](https://github.com/kc-workspace/dotfiles/commit/8c0d9ca0231101ffa9bb663943a4e23f227a9a11))
- **core:** Update source state change by @kamontat ([8d5b762](https://github.com/kc-workspace/dotfiles/commit/8d5b7623230041982a090c9aee65fdd9dfc0ee17))
- **core:** Update source state change by @kamontat ([d605ff7](https://github.com/kc-workspace/dotfiles/commit/d605ff738a804ea19eae72802e258f33acbea414))
- **core:** Update source state change by @kamontat ([939dd31](https://github.com/kc-workspace/dotfiles/commit/939dd31e81a8344f7ba1a6282e400912df87f0ca))
- **core:** Update source state change by @kamontat ([6be33c1](https://github.com/kc-workspace/dotfiles/commit/6be33c13631342d0a234bb17cba6c45e58137614))
- **core:** Update source state change by @kamontat ([f1a20e6](https://github.com/kc-workspace/dotfiles/commit/f1a20e68df5daaebaa92bb2c32188f28221d541d))
- **core:** Update source state change by @kamontat ([f5e264d](https://github.com/kc-workspace/dotfiles/commit/f5e264daaa8a643ec4dc72b0c7d1766aa79c49d7))
- **core:** Update source state change by @kamontat ([beb5627](https://github.com/kc-workspace/dotfiles/commit/beb5627498c5146aef8f20cbc82d1c85adf47062))
- **core:** Update source state change by @kamontat ([2c43408](https://github.com/kc-workspace/dotfiles/commit/2c43408584cd9a6bdb1625869bc4c1b624550070))
- **core:** Update source state change by @kamontat ([ddd2484](https://github.com/kc-workspace/dotfiles/commit/ddd248410d4a31fb8f7b661d4a3664ed7a2cb413))
- **core:** Update source state change by @kamontat ([42ae1fa](https://github.com/kc-workspace/dotfiles/commit/42ae1fa0fcfc4fd8f0fb8f1203031b5c6e7a0af7))
- **core:** Update source state change by @kamontat ([618ffbb](https://github.com/kc-workspace/dotfiles/commit/618ffbb3bb83bd26dc686458115d49c1bc81b19e))
- **core:** Update source state change by @kamontat ([349190d](https://github.com/kc-workspace/dotfiles/commit/349190dd19b255d922fb779897443a4cdf54fd2d))

### New Contributors
* @kc-bot made their first contribution in [#1](https://github.com/kc-workspace/dotfiles/pull/1)
* @kamontat made their first contribution

