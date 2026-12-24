<div align="center">

# stern

> Fork of [dariogriffo/stern-debian](https://github.com/dariogriffo/stern-debian) (MIT); the original packaging is by Dario Griffo. Served at [deb.gaofn.xyz](https://deb.gaofn.xyz) for Debian 12 (bookworm) and 13 (trixie).

**Multi pod and container log tailing for Kubernetes.**

![GitHub Release](https://img.shields.io/github/v/release/stern/stern?display_name=tag)
![GitHub License](https://img.shields.io/github/license/stern/stern)

</div>

## About

stern tails the logs of every pod and container that matches a query and
prints them interleaved, each pod and container in its own colour. The query
is a regular expression on the pod name, or a resource in the form
`<resource>/<name>`, so you don't need the exact pod id. Pods that appear
while stern runs are picked up automatically, and deleted ones drop out.

```sh
stern backend                       # every pod whose name matches "backend"
stern deployment/api -c app         # one deployment, only the "app" container
stern -A -l app=web --since 15m     # a label selector across all namespaces
stern . -n prod -i ERROR --tail 50  # only lines matching ERROR
stern -o json frontend | jq .       # machine-readable output
stern --pager less backend          # page the output, colours kept
```

It filters by namespace, label and field selectors, node, container name and
container state, includes, excludes or highlights lines by regular
expression, and formats lines with Go templates (`--template`) or as JSON.
Defaults can live in `~/.config/stern/config.yaml`.

stern talks to the Kubernetes API directly with your kubeconfig, so `kubectl`
does not have to be installed. A kubeconfig that uses an exec credential
plugin (`aws`, `gke-gcloud-auth-plugin`, `kubelogin`...) still needs that
plugin on the `PATH`.

Bash, zsh and fish completions are included.

**[Read the documentation](https://github.com/stern/stern#usage)**
