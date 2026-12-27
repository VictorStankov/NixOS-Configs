{
  # Both are PHP apps; Caddy talks to their php-fpm sockets directly, see the Caddyfile.
  flake.nixosModules.firefly-iii = {
    config,
    pkgs,
    ...
  }: let
    fireflyCfg = config.services.firefly-iii;
    importerCfg = config.services.firefly-iii-data-importer;
    caddySocketAccess = {
      "listen.owner" = config.services.caddy.user;
      "listen.group" = config.services.caddy.group;
    };
  in {
    services.firefly-iii = {
      enable = true;
      virtualHost = "firefly.internal.vstankov.com";
      poolConfig = caddySocketAccess;
      # Not in the store; create it on the VM once the firefly-iii user exists (after the first deploy):
      #   echo "base64:$(head -c 32 /dev/urandom | base64)" | sudo install -Dm400 -o firefly-iii /dev/stdin /var/lib/secrets/firefly-iii-app-key
      settings = {
        APP_KEY_FILE = "/var/lib/secrets/firefly-iii-app-key";
        # MariaDB to match the old Docker install's dumps. Unix socket auth, so no password.
        DB_CONNECTION = "mysql";
        DB_SOCKET = "/run/mysqld/mysqld.sock";
        DB_DATABASE = "firefly";
        DB_USERNAME = fireflyCfg.user;
        # Set explicitly because php-fpm doesn't pass on the system timezone. The importer must use the
        # same zone, or re-imported transactions get new timestamps and aren't seen as duplicates.
        TZ = "UTC";
      };
    };

    services.mysql = {
      enable = true;
      package = pkgs.mariadb;
      ensureDatabases = ["firefly"];
      ensureUsers = [
        {
          name = fireflyCfg.user;
          ensurePermissions."firefly.*" = "ALL PRIVILEGES";
        }
      ];
    };
    # The module only orders setup after mysql; without the database it can't run at all.
    systemd.services.firefly-iii-setup.requires = ["mysql.service"];

    # Connects to Firefly with an OAuth client ID or personal access token, entered in its web UI.
    services.firefly-iii-data-importer = {
      enable = true;
      virtualHost = "firefly-importer.internal.vstankov.com";
      poolConfig = caddySocketAccess;
      settings = {
        FIREFLY_III_URL = "https://${fireflyCfg.virtualHost}";
        # Dates in import files are read in this zone.
        TZ = fireflyCfg.settings.TZ;
      };
    };
    # The importer submits everything as a batch except the last transaction, and that one request then
    # runs the rules for every journal in the batch, which can take well over the 30s default (CPU time).
    services.phpfpm.pools.firefly-iii.phpOptions.max_execution_time = "300";

    # An import runs inside a single request; PHP's 30s default kills it after a few hundred transactions.
    services.phpfpm.pools.firefly-iii-data-importer.phpOptions = {
      max_execution_time = "0";
      # PHP arms a max_input_time timer at request start and only replaces it with a non-zero
      # max_execution_time, so with 0 the input timer (60s) stays active. -1 makes both use max_execution_time.
      max_input_time = "-1";
      memory_limit = "512M";
    };

    systemd.services.caddy.environment = {
      FIREFLY_III_ROOT = "${fireflyCfg.package}/public";
      FIREFLY_III_SOCKET = config.services.phpfpm.pools.firefly-iii.socket;
      FIREFLY_III_IMPORTER_ROOT = "${importerCfg.package}/public";
      FIREFLY_III_IMPORTER_SOCKET = config.services.phpfpm.pools.firefly-iii-data-importer.socket;
    };
  };
}
