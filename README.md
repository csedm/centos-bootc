# centos-bootc

The stock [CentOS Stream bootc images](https://quay.io/repository/centos-bootc/centos-bootc) with the latest package updates applied. Rebuilt every Saturday, x86_64 only.

| Release | Image |
| --- | --- |
| CentOS Stream 9 | `ghcr.io/csedm/centos-bootc-stream9` |
| CentOS Stream 10 | `ghcr.io/csedm/centos-bootc-stream10` |

`latest` is the newest build. Each build also has a date tag such as `20270102`. Only the 3 newest builds of each release are kept.

A build is only published after it boots in a VM without any failed service.

Move a host to it, then reboot:

```bash
sudo bootc switch ghcr.io/csedm/centos-bootc-stream9:latest
```

The images are not signed.

## Keeping the schedule alive

GitHub turns off scheduled workflows in a public repo after 60 days without activity. When the last commit is 40 days old, a workflow opens an issue assigned to the owner that says what to do. If the schedule was turned off anyway:

```bash
gh workflow enable build.yml && gh workflow enable keepalive-reminder.yml && gh workflow run build.yml
```
