# AWS EC2 Nixos Deployment Template

You need to create an instance first using the ui/terraform/cli. Use the nixos ami images from [here](https://nixos.github.io/amis/).

Once you have those, replace the host in `flake.nix` and add the ssh private key to your ssh agent with `ssh-add path-to-file`.

To publish your changes (from `configuration.nix`)

```bash
colmena build
colmena apply
```

## Secrets
The template also has secrets deployment ready to go with sops/age. The file gets encrypted and decoded using the server ssh key.

```bash
age-keygen -o age.key   # to generate the age key
```

```bash
# located at /etc/ssh/ssh_host_ed25519_key.pub on the server
nix-shell -p ssh-to-age --run 'ssh.pub | ssh-to-age' # to generate the age public key for the server local ssh file
```

Replace the local and server public key values in the `.sops.yaml` file.

Create and edit your secrets using

```bash
sops ./secrets.yaml
```

## Containers/Podman/Services

Read the nixos manual for details, but you can directly control what services run using the configuration file. And use podman/docker to run the services as well.
