{ config, lib, pkgs, ... }:

# Apple's Remote Login uses OpenSSH 10.3, which lacks ML-DSA signatures.
let
  hostKey = "/etc/ssh/ssh_host_mldsa44_ed25519_key";
in {
  system.activationScripts.openssh.text = lib.mkAfter ''
    if [[ ! -s ${hostKey} ]]; then
      ${pkgs.openssh}/bin/ssh-keygen -q -t mldsa44-ed25519 -N "" -C honeycrisp -f ${hostKey}
    fi
  '';

  environment.etc."ssh/sshd_config_malenia".text = ''
    Port 2222
    AddressFamily inet
    PidFile none
    HostKey ${hostKey}
    HostKeyAlgorithms ssh-mldsa44-ed25519
    KexAlgorithms mlkem768x25519-sha256
    AllowUsers breakds@10.77.1.185
    AuthenticationMethods publickey
    PubkeyAcceptedAlgorithms ssh-mldsa44-ed25519
    PasswordAuthentication no
    KbdInteractiveAuthentication no
    AuthorizedKeysFile none
    AuthorizedKeysCommand /bin/cat ${./homelab_malenia_pq.pub}
    AuthorizedKeysCommandUser _sshd
    Subsystem sftp internal-sftp
  '';

  launchd.daemons.sshd-malenia.serviceConfig = {
    ProgramArguments = [
      "${pkgs.openssh}/bin/sshd" "-D"
      "-f" "${config.environment.etc."ssh/sshd_config_malenia".source}"
    ];
    KeepAlive = true;
  };
}
