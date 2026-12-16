# NixOS Configuration

[![NixOS](https://img.shields.io/badge/NixOS-Unstable-red)](https://nixos.org)
[![NixOS](https://img.shields.io/badge/NixOS-Stable-blue)](https://nixos.org)
[![Flakes](https://img.shields.io/badge/Flakes-Enabled-green)](https://nixos.wiki/wiki/Flakes)

This repository contains my personal NixOS configuration files for system and service management, including the services I self-host. Configurations are fully declarative and managed with Nix Flakes.

## Hosts

### Kairos (Primary Desktop)

Primary workstation for daily use, development, and gaming, running GNOME.

### Echo (Home Server)

Central homelab node running 24/7 with high uptime. Provides centralized storage, self-hosted services, and automated backups, while also operating as a low-power HTPC connected to TVs and handling light gaming. Hosts containerized services while maintaining remote accessibility.

### Sky (Public Server)

Publicly accessible server hosting self-managed services such as Jellyfin and other web applications.

`flake.nix` imports `hosts/` for NixOS system configurations and `nix/` for Home Manager configurations. Shared modules live under `modules/`.

## My philosophy and why I use Linux/NixOS

When I say Linux, I mean GNU/Linux.

I tried to keep this section short, but I sperged out. Because it felt honest, I'm keeping it.

I got into computers simply out of interest, not for money. Money is cool because it feeds me and lets me buy equipment, but curiosity is why I'm here. I like diving into how computers work and the friction of struggling through a problem until it makes sense. I'm still learning, and I don't think the feeling of being behind will ever fade. Technology is very vast.
I got into Linux back in 2016 and 2017 because Windows kept breaking and freezing. I had a system-wide freeze once or twice a day that could not be fixed in any way, and a hard reset was my only option. I replaced the RAM and stress-tested every piece of hardware that could be tested, and no faults were found. I inspected every log I could find, and nothing was logged. I tried every solution I found on the internet and spent months debugging it. I was also getting into coding at the time, and dealing with development tooling on Windows felt annoying and not straightforward. At some point I decided to give Linux a try.

When I switched, all of those problems disappeared. No more freezes, no more chasing those bugs, no more bloat, no more telemetry or locked-down features. Everything felt faster. On top of that, the system felt developer-first. The available tools felt like a goldmine, designed specifically for people who want to use a computer beyond just using it. The ecosystem just felt right.

I liked customizing my systems, and my changes were never minor. They still aren't. I used Debian-based, Arch-based, and Fedora systems, where changes felt hidden and out of reach as systems got modified and patched over time. Major system updates always stressed me out because my modifications were extensive, and I would question whether the next major release would work with what I had changed. Could I verify that beforehand? No, because after years of usage and tweaks, it was hard to recall everything I had modified. Even though I tried keeping notes whenever I edited a configuration file, I would still look at old changes and wonder when I added them, what problem they were supposed to fix, whether they were still necessary, or if upstream had already addressed the issue so I could undo them. I did not have clear answers to those questions.

I hate ambiguity. I really do (not just in tech). When something works, I want to know how and why it works: what a system is doing, why a setting is there, whether a line is necessary, and what might break when it changes. Not knowing bothers me.

After years of that struggle, I discovered immutable systems. They solved some of the problems I had faced, though they felt rigid. Fedora Kinoite was my choice. In 2024, I became interested in NixOS. It took me another year to actually start digging into it. Trying it in a virtual machine got me nowhere. It felt overwhelming, complex, and foreign until someone told me to just daily-drive it, so I did. Being forced to use it is what made it click.

NixOS made things more predictable and reduced the ambiguity that bothered me. I still run into problems and wouldn't call it the perfect distribution; ambiguous parts still exist, but managing them is much easier. Everything is in one place and reproducible. I could do a fresh install from my Nix configuration if I ever felt like it and get right back to the same working state. Changes are declared and tracked in version control, so I can see how my setup evolved over time, and I can check the NixOS repositories to track upstream code changes and see how they affect me.

On top of that, I am not running just one host. My machines have heavily overlapping settings while still serving different purposes. Having all of their configurations in one place, taking a modular approach, and reusing parts of declarations across hosts makes managing a complex multi-host setup like mine almost ideal. No other distribution gives me this power, so I'm staying.

My advice if you want to learn NixOS: study the fundamentals, then rawdog it. Use it as your daily driver, not in a virtual machine, and not even as a dual-boot. It is stressful, and it is anti-productivity if you rely on one working system for your job, but being extreme is what yields good outcomes for me. Huge learning curve, completely worth it.

<img width="800" height="777" alt="fef4e7f73fbca41179060500174f1448d16fb8c9(1)" src="https://github.com/user-attachments/assets/c5064399-c04a-44e2-9d02-655c4c86b5da" />


### Is this vibe-coded?

No. I got into Nix and NixOS before vibe coding was a thing, and I learned it the hard way.

### Do I refuse to use AI?

No. For professional business work, I can use AI, and I am good at it when it isn't a personal project and the requirements aren't defined by me. I also can use non-agentic AI for non-technical subjects because it is convenient.

I sometimes use AI for light English proofreading when something needs to look professional and presentable, just to catch minor spelling, punctuation, or formatting mistakes I might miss without changing my wording or meaning.

For hobby, side or personal projects, I don't use AI to do the work for me. I see them as art. I like owning the internals of what I build. I try not to ask for help right away; I give myself time to understand what is wrong. If I am really stuck, I might ask a non-agentic chatbot for clues in an assistant style, pointing me toward where the problem could be.

Looking for answers on Google or StackOverflow used to mean digging through other people's posts. A good part of that was seeing the exact problem they faced, what they tried that didn't work, and what eventually did. That is completely different from an LLM handing you a straight answer. Trial and error is how experience is gained. Now search results mostly surface AI-generated content. The world feels like it is splitting into surface-level prompters who have no idea how or why anything works, and people who dive deep because they are genuinely curious. I want to be the latter.

## Deploying the configuration to a server

Reference notes for deploying one of these hosts (`kairos`, `echo`, or `sky`), especially on a remote machine or VPS. Assumes familiarity with NixOS and Nix Flakes.

### Assumptions and safety

- `flake.nix` defines a `nixosConfigurations.<hostname>` output for the target host under `hosts/`.
- Secrets are managed with `agenix`, and each target machine's SSH host public key is listed in `secrets/secrets.nix`.
- Never commit private keys or plaintext secrets to the repository. The target machine must have its private SSH host key available when `agenix` decrypts secrets.
- Keep an out-of-band rescue or web console open before changing networking, SSH, or firewall settings on a remote machine.

### Pre-deployment checklist

- [ ] Confirm the host directory and `nixosConfigurations.<hostname>` output exist, and `networking.hostName` matches the target.
- [ ] Update `flake.lock` locally only when you intentionally want newer inputs, and commit it so the installer and target evaluate the same versions.
- [ ] Verify that all required encrypted `.age` files exist in `secrets/` and include the target host's public key in `secrets/secrets.nix`.
- [ ] Verify SSH access and keep a provider rescue or web console available.
- [ ] Back up critical data on the target before repartitioning or replacing an existing installation.

### Common commands

Clone the repository on a target (prefix with `sudo nix-shell -p git --run "..."` on a minimal live ISO without `git`):

```sh
# HTTPS
git clone https://github.com/exil0867/nixcfg

# SSH
git clone git@github.com:exil0867/nixcfg

cd nixcfg
```

Build, test, apply, update, or roll back a host configuration:

```sh
sudo nixos-rebuild build --flake path:.#<hostname>
sudo nixos-rebuild test --flake path:.#<hostname>
sudo nixos-rebuild switch --flake path:.#<hostname>

# Apply using the current machine's host name
sudo nixos-rebuild switch --flake path:.#$(hostname)

# Update flake inputs intentionally
nix flake update

# Roll back to the previous generation
sudo nixos-rebuild switch --rollback
```

Fresh install from a live environment (root mounted at `/mnt`, repository placed at `/mnt/etc/nixos/flake`):

```sh
sudo nixos-install --flake path:/mnt/etc/nixos/flake#<hostname>
```

Stream encrypted secrets to a live installer without writing unencrypted files to disk:

```sh
tar -czf - -C /path/to/nixcfg secrets \
  | ssh nixos@<target-ip> "sudo tar -xzf - -C /mnt/etc/nixos/flake/"
```

Fix Git ownership warnings when running `sudo` inside a user-owned checkout:

```sh
sudo git config --global --add safe.directory /path/to/nixcfg
```

### Machine-agnostic workflow

1. Prepare the repository locally: ensure `hosts/<hostname>` and `nixosConfigurations.<hostname>` exist, encrypt required secrets with `agenix`, and commit `flake.lock`.
2. Transfer the repository and encrypted `secrets/` directory to the target (`tar` over SSH, `scp`, or `rsync`). Ensure `root` can read the checkout and add `safe.directory` if running `sudo` on a user-owned path.
3. Apply the configuration: run `sudo nixos-install --flake path:/mnt/etc/nixos/flake#<hostname>` for a fresh installation, or `sudo nixos-rebuild switch --flake path:.#<hostname>` on an existing host.
4. Reboot after a fresh installation, verify boot and service health with `journalctl -b -p err` and `systemctl status <service>`, and apply subsequent changes by editing the checkout and rebuilding.

### VPS-specific notes

- Keep the provider's web console open before touching network interfaces, firewall rules, or SSH configuration.
- For fresh VPS installations, stage both the repository and `secrets/` under `/mnt/etc/nixos/flake` and transfer secrets via `tar` over SSH rather than leaving copies in a user home directory.
- `hosts/sky` defines static network addressing and interface settings; check them against the VPS hardware before deploying.

## Secrets and `agenix` workflow

Add the target host's SSH public key to `secrets/secrets.nix`:

```nix
"service/secret-name.age".publicKeys = [ sky_key ];
```

Create or edit the secret from inside `secrets/` so `agenix` picks up `secrets.nix`:

```sh
mkdir -p secrets/service
cd secrets
agenix -e service/secret-name.age
cd ..
```

Declare the secret in the host or module configuration and reference its runtime path:

```nix
age.secrets."service/secret-name".file = ../../secrets/service/secret-name.age;
# Referenced in service options via: config.age.secrets."service/secret-name".path
```

Run `agenix --rekey` after adding or rotating host keys, and commit only the encrypted `.age` files.

## Adding a host

```sh
mkdir -p hosts/<hostname>
nixos-generate-config --dir hosts/<hostname>
```

Wire the new host into `hosts/default.nix` and configure its system options under `hosts/<hostname>/`.

## Troubleshooting

- **Flake output not found:** Verify the path before `#` and ensure the host name matches `nixosConfigurations.<hostname>`.
- **Missing or unreadable secret:** Confirm the `.age` file exists under `secrets/`, the target host's SSH public key is listed in `secrets/secrets.nix`, and the target's private SSH host key is present.
- **Dubious ownership under `sudo`:** Add the checkout path with `git config --global --add safe.directory`.
- **Broken boot or failing service:** Inspect `journalctl -b -p err` or `systemctl status <service>`, or revert with `sudo nixos-rebuild switch --rollback`.
