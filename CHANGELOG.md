# Changelog

## [3.6.0](https://github.com/mpriscella/dotfiles/compare/v3.5.0...v3.6.0) (2026-12-29)


### Features

* Add mlx-lm to the agent worker ([#129](https://github.com/mpriscella/dotfiles/issues/129)) ([3aaacad](https://github.com/mpriscella/dotfiles/commit/3aaacad57897214a762352e65c5850db72e88693))
* Forward Vite alongside a Laravel forward in Rex ([#130](https://github.com/mpriscella/dotfiles/issues/130)) ([582562a](https://github.com/mpriscella/dotfiles/commit/582562a521fbd7392883d4f6ae9d61f53b0510de))
* Install Codex with npm instead of Homebrew and nixpkgs ([#128](https://github.com/mpriscella/dotfiles/issues/128)) ([3842234](https://github.com/mpriscella/dotfiles/commit/38422341698ab6c914ead33d58395ad2ecb27741))

## [3.5.0](https://github.com/mpriscella/dotfiles/compare/v3.4.0...v3.5.0) (2026-12-09)


### Features

* Add a Neovim language manifest checked against the Nix profile ([#125](https://github.com/mpriscella/dotfiles/issues/125)) ([449071f](https://github.com/mpriscella/dotfiles/commit/449071f66b14a51c9c035c9a3385aa10d95a6458))
* Add Rust toolchain and Neovim support for Rust ([#124](https://github.com/mpriscella/dotfiles/issues/124)) ([c83fb5b](https://github.com/mpriscella/dotfiles/commit/c83fb5b48582f89a17aa18a47e0f73cf85798876))
* Add the ws fish function and a launchd agent that sweeps merged workspaces ([#121](https://github.com/mpriscella/dotfiles/issues/121)) ([2037d60](https://github.com/mpriscella/dotfiles/commit/2037d60639b4802d5a8d7f8ce9e27dd1abca05ad))

## [3.4.0](https://github.com/mpriscella/dotfiles/compare/v3.3.0...v3.4.0) (2026-11-19)


### Features

* Rex terminal, toolbox plugin migration, and nh clean ([#114](https://github.com/mpriscella/dotfiles/issues/114)) ([cdc42f5](https://github.com/mpriscella/dotfiles/commit/cdc42f5160478728251679c13dd04eb097b60657))
* Set up macbook-pro-m3 as an agent worker ([#116](https://github.com/mpriscella/dotfiles/issues/116)) ([e9b3d98](https://github.com/mpriscella/dotfiles/commit/e9b3d98d26fe06689df5bf935c2222fe247666aa))

## [3.3.0](https://github.com/mpriscella/dotfiles/compare/v3.2.0...v3.3.0) (2026-10-01)


### Features

* Fireworks gateway module for Claude Code and OpenCode ([#112](https://github.com/mpriscella/dotfiles/issues/112)) ([544679e](https://github.com/mpriscella/dotfiles/commit/544679ee2ec69d9ce5f141fd7c3d336fc12835a2))
* PHP 8.5 across tooling, translucent Ghostty, UTM cask ([#111](https://github.com/mpriscella/dotfiles/issues/111)) ([3072620](https://github.com/mpriscella/dotfiles/commit/30726202921628d2035dc9918e0b0122d03e4655))
* September 2026 ([#108](https://github.com/mpriscella/dotfiles/issues/108)) ([5789c12](https://github.com/mpriscella/dotfiles/commit/5789c1231f577a9382dfa2d34d44665937c179ad))
* Share skills and MCP servers with OpenCode ([#113](https://github.com/mpriscella/dotfiles/issues/113)) ([a62fd2e](https://github.com/mpriscella/dotfiles/commit/a62fd2ebacdd64dbe417d72ba2189ec513b0b08e))


### Bug Fixes

* Put the Nix profile on PATH and start fish in Codespaces ([#110](https://github.com/mpriscella/dotfiles/issues/110)) ([4ea993e](https://github.com/mpriscella/dotfiles/commit/4ea993ea0674b8a763a39617f1c336d0ba0912a8))

## [3.2.0](https://github.com/mpriscella/dotfiles/compare/v3.1.0...v3.2.0) (2026-09-02)


### Features

* August 2026 ([#106](https://github.com/mpriscella/dotfiles/issues/106)) ([e461e7a](https://github.com/mpriscella/dotfiles/commit/e461e7ad4c45920c2ae1306e289b04d65de7abd0))

## [3.1.0](https://github.com/mpriscella/dotfiles/compare/v3.0.0...v3.1.0) (2026-08-03)


### Features

* July 2026 ([#104](https://github.com/mpriscella/dotfiles/issues/104)) ([a7d93e4](https://github.com/mpriscella/dotfiles/commit/a7d93e4ef71764731199e7b7e68ab8987998d990))

## [3.0.0](https://github.com/mpriscella/dotfiles/compare/v2.5.0...v3.0.0) (2026-06-27)


### ⚠ BREAKING CHANGES

* Nix is now managed by upstream Nix + nix-darwin instead of Determinate Nix. Hosts running a Determinate install must uninstall it (and its determinate-nixd daemon) before applying this configuration; nix-darwin otherwise refuses to take over Nix management. Fresh installs are handled by the rewritten install.sh. The macbook-pro-m3 and macbook-air-m4 configurations have also been removed.

### Features

* June 2026 ([#101](https://github.com/mpriscella/dotfiles/issues/101)) ([e704b8f](https://github.com/mpriscella/dotfiles/commit/e704b8f95e1d545e59d0404cebc9ab3cf9cb9898))

## [2.5.0](https://github.com/mpriscella/dotfiles/compare/v2.4.0...v2.5.0) (2026-06-01)


### Features

* May 2026 ([#99](https://github.com/mpriscella/dotfiles/issues/99)) ([6659f52](https://github.com/mpriscella/dotfiles/commit/6659f524400fb161921052abc70df87814003be3))

## [2.4.0](https://github.com/mpriscella/dotfiles/compare/v2.3.0...v2.4.0) (2026-05-08)


### Features

* April 2026 ([#97](https://github.com/mpriscella/dotfiles/issues/97)) ([d65ba61](https://github.com/mpriscella/dotfiles/commit/d65ba612830065f861ea663fc81d8b61617900ce))

## [2.3.0](https://github.com/mpriscella/dotfiles/compare/v2.2.0...v2.3.0) (2026-03-15)


### Features

* February & March 2026 ([#95](https://github.com/mpriscella/dotfiles/issues/95)) ([a72fcf7](https://github.com/mpriscella/dotfiles/commit/a72fcf70b0dd5eaea444d52dcbf1c9e6cfeddd5d))

## [2.2.0](https://github.com/mpriscella/dotfiles/compare/v2.1.0...v2.2.0) (2026-01-30)


### Features

* January 2026 ([#93](https://github.com/mpriscella/dotfiles/issues/93)) ([3cd8c63](https://github.com/mpriscella/dotfiles/commit/3cd8c6346bbdd382f8a9691f5e6198f7cd89efae))

## [2.1.0](https://github.com/mpriscella/dotfiles/compare/v2.0.0...v2.1.0) (2026-01-11)


### Features

* Automatically track main branch when initializing jujutsu ([#91](https://github.com/mpriscella/dotfiles/issues/91)) ([351a114](https://github.com/mpriscella/dotfiles/commit/351a1140e69757ae009e7c3a68c8db72c3fd8929))

## [2.0.0](https://github.com/mpriscella/dotfiles/compare/v1.6.0...v2.0.0) (2026-01-11)


### ⚠ BREAKING CHANGES

* Rewrite nix-darwin and home-manager configurations ([#62](https://github.com/mpriscella/dotfiles/issues/62))

### Features

* Add a minimal flake template ([#72](https://github.com/mpriscella/dotfiles/issues/72)) ([d5e927e](https://github.com/mpriscella/dotfiles/commit/d5e927ea70afa5a8401e7054af8ddaff3e9d40d9))
* Add darwin configuration for Macbook Pro M5 ([#78](https://github.com/mpriscella/dotfiles/issues/78)) ([5c5108c](https://github.com/mpriscella/dotfiles/commit/5c5108c47da6813401ec565bce6078bb412bef90))
* Claude Updates ([#86](https://github.com/mpriscella/dotfiles/issues/86)) ([a96f28e](https://github.com/mpriscella/dotfiles/commit/a96f28e6430f63c0a85cf0825ef53827ef013ce5))
* Cleanup neovim configurations ([#71](https://github.com/mpriscella/dotfiles/issues/71)) ([42c5a5f](https://github.com/mpriscella/dotfiles/commit/42c5a5f88f84aee1a51e3e8ee1a77667f013a562))
* Cleanup nix module inputs ([#82](https://github.com/mpriscella/dotfiles/issues/82)) ([3c2a5b6](https://github.com/mpriscella/dotfiles/commit/3c2a5b6c8558b2a962f00e2d56e86c39d2605959))
* Commit local updates ([#69](https://github.com/mpriscella/dotfiles/issues/69)) ([d79d029](https://github.com/mpriscella/dotfiles/commit/d79d029b1ad95c7b44696dca3d99ae71f6445f2f))
* Configure python LSP ([#77](https://github.com/mpriscella/dotfiles/issues/77)) ([f876de7](https://github.com/mpriscella/dotfiles/commit/f876de77a8da3e04d2d605336bb08ce80187354c))
* December 2025 Update ([#84](https://github.com/mpriscella/dotfiles/issues/84)) ([2453908](https://github.com/mpriscella/dotfiles/commit/24539083bd2bec95ea51e48e80c79a1950010965))
* Fix issues in :checkhealth report ([#80](https://github.com/mpriscella/dotfiles/issues/80)) ([b8f16b9](https://github.com/mpriscella/dotfiles/commit/b8f16b92bc956e392714a721703a599ab69d974e))
* Fix PHP docblock functionality ([#85](https://github.com/mpriscella/dotfiles/issues/85)) ([94d2054](https://github.com/mpriscella/dotfiles/commit/94d2054a8879d7fddb19e1a50afd887e29bb5c97))
* Install Claude Code ([#87](https://github.com/mpriscella/dotfiles/issues/87)) ([59fdb49](https://github.com/mpriscella/dotfiles/commit/59fdb49d4cdc373a6d9aad4a4babe74424456142))
* Install git-blame Neovim plugin and DevToys ([#81](https://github.com/mpriscella/dotfiles/issues/81)) ([7b50ae2](https://github.com/mpriscella/dotfiles/commit/7b50ae22c6fa9f5c474aefcb173add461c3f811f))
* Markdown specific language settings ([#76](https://github.com/mpriscella/dotfiles/issues/76)) ([1634923](https://github.com/mpriscella/dotfiles/commit/16349233f281e5a1e4d9f5dcaa185bd8c5b0b35c))
* Replace snacks.nvim picker with Telescope ([#83](https://github.com/mpriscella/dotfiles/issues/83)) ([0ee9521](https://github.com/mpriscella/dotfiles/commit/0ee9521593ad7070bc37b1cfdeba9731fe550d12))
* Rewrite LSP configurations ([#70](https://github.com/mpriscella/dotfiles/issues/70)) ([4a29b8a](https://github.com/mpriscella/dotfiles/commit/4a29b8a4f85130f23e8f8b693ce375b2eb12e5bb))
* Rewrite nix-darwin and home-manager configurations ([#62](https://github.com/mpriscella/dotfiles/issues/62)) ([779373a](https://github.com/mpriscella/dotfiles/commit/779373a1d8631f620999ed1c391684409c252d14))
* Update Neovim configuration and plugins; add keybindings, modif… ([#65](https://github.com/mpriscella/dotfiles/issues/65)) ([55ebb86](https://github.com/mpriscella/dotfiles/commit/55ebb8669773d0db0b349eb2e407580f4bab969b))
* Update Nixpkgs ([#75](https://github.com/mpriscella/dotfiles/issues/75)) ([77e44c7](https://github.com/mpriscella/dotfiles/commit/77e44c7141499465b825913116c70cc03550f860))
* Update Nixpkgs, install laravel, configure nvim-tree ([#79](https://github.com/mpriscella/dotfiles/issues/79)) ([8966aa9](https://github.com/mpriscella/dotfiles/commit/8966aa9df935404f4c456b6c908ade6956b92ed4))
* Updated flake inputs ([#66](https://github.com/mpriscella/dotfiles/issues/66)) ([fb02de1](https://github.com/mpriscella/dotfiles/commit/fb02de14182001bbd67fb6bc59384eff7e4dac7c))
* Updates to README.md, cleaned up home.nix ([#68](https://github.com/mpriscella/dotfiles/issues/68)) ([453e634](https://github.com/mpriscella/dotfiles/commit/453e6343f78e938d7df5d35829d11cc9685738f4))
* Use homebrew for installing certain GUI apps on MacOS ([#73](https://github.com/mpriscella/dotfiles/issues/73)) ([182bf6a](https://github.com/mpriscella/dotfiles/commit/182bf6a72c578a2d397524ecc71b326c8143dbca))
* Use remote version of vscpanel ([#74](https://github.com/mpriscella/dotfiles/issues/74)) ([38d32ec](https://github.com/mpriscella/dotfiles/commit/38d32ec1250c50255c222c3ca89a77f6861f6251))

## [1.6.0](https://github.com/mpriscella/dotfiles/compare/v1.5.0...v1.6.0) (2024-11-05)


### Features

* Add harpoon plugin, as well as other small changes ([#56](https://github.com/mpriscella/dotfiles/issues/56)) ([8029fde](https://github.com/mpriscella/dotfiles/commit/8029fdebcc8cf40c648eaa5c5e43ec3c9b870705))
* Add Lazygit ([#54](https://github.com/mpriscella/dotfiles/issues/54)) ([1b015ae](https://github.com/mpriscella/dotfiles/commit/1b015ae6ca47b66dbfdd0c3b25e25ab7c9ef9bda))
* Ensure devcontainers cli is installed and add aliases for up and exec ([#53](https://github.com/mpriscella/dotfiles/issues/53)) ([1b0d480](https://github.com/mpriscella/dotfiles/commit/1b0d4802d4f6c3bbb147d792b09530ce2527e13c))
* Re-write neovim config based on kickstart ([#49](https://github.com/mpriscella/dotfiles/issues/49)) ([c334be0](https://github.com/mpriscella/dotfiles/commit/c334be00da744129e7860e01663fccced2511823))
* Small fixes ([#51](https://github.com/mpriscella/dotfiles/issues/51)) ([2f6526e](https://github.com/mpriscella/dotfiles/commit/2f6526e998a0be1d3e84072fdfdb4e53a4d6080f))


### Bug Fixes

* Add LANG and TERM env vars to .zshrc ([#52](https://github.com/mpriscella/dotfiles/issues/52)) ([88c5980](https://github.com/mpriscella/dotfiles/commit/88c59802a2ad366bb6b48f8d3c0f28131e8ed6f0))
* Syncing local changes ([#55](https://github.com/mpriscella/dotfiles/issues/55)) ([6ccfdbc](https://github.com/mpriscella/dotfiles/commit/6ccfdbc9429832e7de5f54d8fc99046a770cb66c))

## [1.5.0](https://github.com/mpriscella/dotfiles/compare/v1.4.1...v1.5.0) (2024-09-13)


### Features

* Install atuin ([#47](https://github.com/mpriscella/dotfiles/issues/47)) ([7bdbc36](https://github.com/mpriscella/dotfiles/commit/7bdbc360a6e86b679e1c59ae90584268ecebb7d2))

## [1.4.1](https://github.com/mpriscella/dotfiles/compare/v1.4.0...v1.4.1) (2024-09-12)


### Bug Fixes

* Fix script to install lazy.nvim ([#45](https://github.com/mpriscella/dotfiles/issues/45)) ([7f42a23](https://github.com/mpriscella/dotfiles/commit/7f42a2364146e72bb6f428abacf5801e59823f89))

## [1.4.0](https://github.com/mpriscella/dotfiles/compare/v1.3.0...v1.4.0) (2024-08-30)


### Features

* Add ssm-node k9s plugin ([#44](https://github.com/mpriscella/dotfiles/issues/44)) ([8aa25b9](https://github.com/mpriscella/dotfiles/commit/8aa25b92df13b894446d939b56518872359e456b))
* Tmux config updates, add Wezterm, K9 plugin ([#38](https://github.com/mpriscella/dotfiles/issues/38)) ([400c067](https://github.com/mpriscella/dotfiles/commit/400c06771e55c84abd2c62dee25fd5e76d674e44))


### Bug Fixes

* Fixed shellcheck warnings ([#43](https://github.com/mpriscella/dotfiles/issues/43)) ([d01f416](https://github.com/mpriscella/dotfiles/commit/d01f4166969d51885721c200fd0d2ce18b505af3))

## [1.3.0](https://github.com/mpriscella/dotfiles/compare/v1.2.0...v1.3.0) (2024-03-31)


### Features

* Add telescope and toggleterm plugins ([#36](https://github.com/mpriscella/dotfiles/issues/36)) ([3352a52](https://github.com/mpriscella/dotfiles/commit/3352a524848ce8f76c514b9372a96febc2994da1))

## [1.2.0](https://github.com/mpriscella/dotfiles/compare/v1.1.2...v1.2.0) (2024-02-14)


### Features

* Simplify dependency installation ([#32](https://github.com/mpriscella/dotfiles/issues/32)) ([61f9b99](https://github.com/mpriscella/dotfiles/commit/61f9b999c757a003c2f5d42d932a450e099b493f))

## [1.1.2](https://github.com/mpriscella/dotfiles/compare/v1.1.1...v1.1.2) (2024-02-13)


### Bug Fixes

* Install neovim from source ([#30](https://github.com/mpriscella/dotfiles/issues/30)) ([8651e57](https://github.com/mpriscella/dotfiles/commit/8651e576a81842b111e4df7657be30109cddd2e4))

## [1.1.1](https://github.com/mpriscella/dotfiles/compare/v1.1.0...v1.1.1) (2024-02-13)


### Bug Fixes

* Use -p instead of --parents for mkdir ([#28](https://github.com/mpriscella/dotfiles/issues/28)) ([cb3bad6](https://github.com/mpriscella/dotfiles/commit/cb3bad64d32026e5af3f1f377b1fa986b74d29ec))

## [1.1.0](https://github.com/mpriscella/dotfiles/compare/v1.0.0...v1.1.0) (2024-02-11)


### Features

* Create lua config for Neovim ([#23](https://github.com/mpriscella/dotfiles/issues/23)) ([79816f6](https://github.com/mpriscella/dotfiles/commit/79816f61263a441aee83fc70075b4ea779982d35))
