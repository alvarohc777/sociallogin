# sociallogin (sociallogin)

Django-Allauth Social Login
Headless social login app with Django-Allauth and Django-Ninja backend, Quasar (Vue.js) frontend. Hosted on Azure App Service with sidecar containers (Nginx and Gunicorn). Supports Google, GitHub, and Discord logins, tracks active sessions, and manages providers.

To deploy or publish a version, see [docs/deploy-azure.md](docs/deploy-azure.md).

## Install the dependencies
```bash
yarn
# or
npm install
```

### Start the app in development mode (hot-code reloading, error reporting, etc.)
```bash
quasar dev
```


### Lint the files
```bash
yarn lint
# or
npm run lint
```



### Build the app for production
```bash
quasar build
```

### Customize the configuration
See [Configuring quasar.config.js](https://v2.quasar.dev/quasar-cli-vite/quasar-config-js).
