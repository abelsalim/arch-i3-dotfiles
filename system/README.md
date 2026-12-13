# Ajustes de Sistema (`/etc`)

## `faillock.conf`

Política do `pam_faillock` aplicada ao `i3lock` e às TTYs (`deny = 10` e `unlock_time = 1`), evitando bloqueios de 10 minutos por erros acidentais de digitação.

### Aplicar em uma instalação limpa

```bash
sudo install -D -m 0644 -o root -g root ~/code/arch-i3-dotfiles/system/faillock.conf /etc/security/faillock.conf
```

### Atualizar cópia no repositório

```bash
install -D -m 0644 /etc/security/faillock.conf ~/code/arch-i3-dotfiles/system/faillock.conf
```
