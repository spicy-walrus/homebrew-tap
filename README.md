# Homebrew tap of spicy-walrus

[zesty-fault-proxy](https://github.com/spicy-walrus/zesty-fault-proxy) makes chosen HTTPS requests of a browser or mobile app fail, so you can
test what the app does then. For Apple silicon Macs, and x86_64 Linux with glibc 2.39 or
newer (Ubuntu 24.04, Debian 13): on an older one it installs but does not start.

```sh
brew install spicy-walrus/tap/fault-proxy
fault-proxy --version
```

To upgrade: `brew update && brew upgrade fault-proxy`, then stop `fault-proxy serve` and start it again. A running one stays the old version.

To remove it: `fault-proxy restore` first, which undoes what it changed on devices and this Mac, then `brew uninstall fault-proxy`.
Its certificate authority and settings stay in `~/.config/fault-proxy`.

If `fault-proxy --version` shows another version than Homebrew installed, an older copy comes first in your PATH, often in `~/.local/bin`:
`which -a fault-proxy` lists them all.

## Where it comes from

The formula installs the archive that the project's [release workflow](https://github.com/spicy-walrus/zesty-fault-proxy/blob/main/.github/workflows/release.yml)
built and attached to its [release](https://github.com/spicy-walrus/zesty-fault-proxy/releases), checked against its SHA-256 sum. Nothing is
compiled on your machine. The program is under MIT or Apache-2.0, at your option; this tap is under [MIT](LICENSE).

## A new version

After the release, `./update.sh 0.4.0` puts the version and both sums into the formula and checks it with `brew style` and `brew audit`, in a
Homebrew of its own that it deletes again. It commits nothing.
