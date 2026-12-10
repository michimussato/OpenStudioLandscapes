{ pkgs, lib, config, inputs, ... }:

# Templates
# - https://github.com/myrheimb/devenv-python-uv
# - https://gitlab.com/devenv-templates/python

{
  # https://devenv.sh/basics/
  # Default Configs location where the an
  # OpenStudioLandscapes-OpenRV-Builder
  # subdirectory will be created:
  # - ~/.config/OpenStudioLandscapes
  env = {
    # Sensor Status can be one of:
    # - STOPPED
    # - RUNNING
    # OPENSTUDIOLANDSCPES_OPENRV_BUILDER__NTFY_SENSOR_STATUS = "RUNNING";
    # OPENSTUDIOLANDSCPES_OPENRV_BUILDER__CHECK_FOR_NEW_COMMITS_SENSOR_STATUS = "STOPPED";
    # Sensor interval in hours:
    # OPENSTUDIOLANDSCPES_OPENRV_BUILDER__CHECK_FOR_NEW_COMMITS_SENSOR_INTERVAL = "48";

#    DAGSTER_HOME_MS = "${config.devenv.root}/.dagster_home/.mysql";
#    DAGSTER_WORKSPACE_MS = "${config.devenv.root}/.dagster_home/.mysql/workspace.yaml";

    DAGSTER_HOME_PG = "${config.devenv.root}/devenv_test/dagster_home/postgres";
    DAGSTER_WORKSPACE_PG = "${config.devenv.root}/devenv_test/workspace.yaml";

    POSTGRES_USER = "postgres";
    POSTGRES_PASSWORD = "mysecretpassword";
    POSTGRES_DB = "postgres";

    # OpenStudioLandscapes Vars
    OPENSTUDIOLANDSCAPES__ATTACH_GRAFANA_ALLOY_TO_COMPOSE_SCOPE = "0";
    OPENSTUDIOLANDSCAPES__AUTO_FIX_MISSING_KEYS = "0";
    OPENSTUDIOLANDSCAPES__ATTACH_PANGOLIN_SITE_TO_COMPOSE_SCOPE = "0";
    OPENSTUDIOLANDSCAPES__DOMAIN_WAN = "openstudiolandscapes.meemoo.ch";
    DOCKER_CONFIG_JSON = "${config.devenv.root}/.docker/config.json";
#    OPENSTUDIOLANDSCAPES_CONFIGS_ROOT = "${config.devenv.root}/devenv_test/config/OpenStudioLandscapes";
    OPENSTUDIOLANDSCAPES__CONFIGSTORE_ROOT = "${config.devenv.root}/devenv_test/config";
    OPENSTUDIOLANDSCAPES__CONFIGSTORE_VCS = "${config.devenv.root}/devenv_test/config";
    OPENSTUDIOLANDSCAPES__DOT_LANDSCAPES_ROOT = "${config.devenv.root}/devenv_test/landscapes";
    OPENSTUDIOLANDSCAPES__LOGS_ROOT = "${config.devenv.root}/devenv_test/logs/OpenStudioLandscapes";
  };

  # https://devenv.sh/packages/
  packages = [
    pkgs.git
    pkgs.docker
    # pkgs.apptainer
    # pkgs.gocryptfs  # This is actually a runtime dependency
    # pkgs.sudo
    # pkgs.polkit  # pkexec
    pkgs.postgresql_17
    pkgs.libpq
  ];

  languages.python = {
    enable = true;
    venv.enable = true;
    uv = {
      enable = true;
      sync = {
        enable = true;
        allGroups = true;             # Install all dependency groups
        # groups = [ "dev" ];  # Or pick specific ones
        # extras = [ "plotting" ];    # Specific extras
        allExtras = true;           # All extras
      };
    };
    version = "3.11";
  };

  # https://devenv.sh/languages/
  # languages.rust.enable = true;

  # https://devenv.sh/processes/
  # processes.dev.exec = "${lib.getExe pkgs.watchexec} -n -- ls -la";
  processes = {
#    dagster-mysql = {
#      ports.dagit.allocate = 3000;
#      exec = "";
#    };
    dagster-postgres = {
      ports.dagit.allocate = 3000;

      exec = "";
    };
  };

  # Files
  # - https://devenv.sh/creating-ficwd =les/
  #
  # Docker Config File
  # Todo:
  #  - [ ] This was just a proof of concept
  #  - [ ] Find a better, clearer implementation
  #        the path to the Docker config.json is
  #        set in `.config/OpenStudioLandscapes/OpenStudioLandscapes-OpenRV-Builder/resource_docker_config.yaml`
  files.".docker/config.json" = {
    copyMode = "symlink";
    json = {};
  };

#  # .devenv_test/dagster_home/mysql/dagster.yaml
#  files."./devenv_test/dagster_home/mysql/dagster.yaml" = {
#    copyMode = "symlink";
#    yaml = {
#      auto_materialize = {
#        enabled = true;
#        use_sensors = false;
#      };
#      concurrency = {
#        default_op_concurrency_limit = 1;
#      };
#      run_queue = {
#        block_op_concurrency_limited_runs = {
#          enabled = true;
#        };
#        max_concurrent_runs = 1;
#      };
#      telemetry = {
#        enabled = false;
#      };
#    };
#  };

#  # ./devenv_test/.gitignore
#  # - won't work as a symlink
#  files."./devenv_test/.gitignore" = {
#    copyMode = "symlink";
#    text = ''
#      *
#      workspace.yaml
#    '';
#  };

#  # .dagster_home_mysql/workspace.yaml
#  files.".dagster_home/workspace.yaml" = {
#    copyMode = "seed";
#    yaml = {
#      load_from = [
#        {
#          python_module = {
#            module_name = "OpenStudioLandscapes.OpenRV_Builder._definitions_with_upstream_specs";
#            location_name = "OpenStudioLandscapes-OpenRV-Builder";
#          };
#        }
#      ];
#    };
#  };

  # .dagster_home_postgres/dagster.yaml
  files."./devenv_test/dagster_home/postgres/dagster.yaml" = {
    copyMode = "symlink";
    yaml = {
      auto_materialize = {
        enabled = true;
        use_sensors = true;
      };
      # concurrency = {
      #   default_op_concurrency_limit = 1;
      # };
      run_queue = {
        block_op_concurrency_limited_runs = {
          enabled = true;
        };
        max_concurrent_runs = 1;
      };
      telemetry = {
        enabled = false;
      };
      storage = {
        postgres = {
          postgres_db = {
            db_name = config.env.POSTGRES_DB;
            username = config.env.POSTGRES_USER;
            # username = builtins.getEnv "USER";
            password = config.env.POSTGRES_PASSWORD;
            hostname = "localhost";
            # I have not found this anywhere in the docs:
            # - why not `config.services.postgres.port.value`?
            port = config.services.postgres.port;
            # port = "${toString config.processes.dagster-mysql.ports.dagit.value}";
          };
        };
      };
    };
  };

  # .dagster_home_postgres/workspace.yaml
  files."./devenv_test/workspace.yaml" = {
    copyMode = "symlink";
    yaml = {
      load_from = [
        {
          python_module = {
            module_name = "OpenStudioLandscapes.engine.definitions";
            location_name = "OpenStudioLandscapes Engine";
          };
        }
      ];
    };
  };

  # install-features-local
  # - installs locally clone Features found
  #   in ./.features/
  # - path of .features is hard coded for now
  #   and is expected in the root dir of the
  #   OpenStudioLandscapes Git repository
  scripts.install-features-local.exec = ''
    pushd ${config.devenv.root} || exit 1

    for d in ./.features/*
    do
      echo "Installing \"$(basename ''${d})\"..."
      # echo "''${d}"
      uv pip install --editable "''${d}"
      echo "Done."
    done

    pushd || exit 1
  '';

  # install-features-repo (example; not functional atm)
  # (devenv) [michael@lenovo OpenStudioLandscapes] (devenv-migration)$ install-features-repo
  # [11-29-2026 10:55:42] [DEBUG   ]:    [OpenStudioLandscapes.cli] args = ['clone-feature', '--repo=https://github.com/michimussato/OpenStudioLandscapes-Kitsu.git', '--install']
  # [11-29-2026 10:55:42] [INFO    ]:    [OpenStudioLandscapes.cli] Parsing arguments...
  # [11-29-2026 10:55:42] [DEBUG   ]:    [OpenStudioLandscapes.cli] Args parsed = Namespace(verbosity='WARNING', attach_grafana_alloy_to_compose_scope='0', attach_pangolin_site_to_compose_scope='0', domain_wan='openstudiolandscapes.meemoo.ch', config_store=PosixPath('~/.config/OpenStudioLandscapes/config-store'), config_store_vcs=PosixPath('~/.config/OpenStudioLandscapes/config-store'), landscapes_root=PosixPath('~/.local/share/OpenStudioLandscapes'), logs_root=PosixPath('~/.config/OpenStudioLandscapes'), landscapes_id=None, auto_fix_missing_keys='0', skip_update_check=False, auto_update=False, keepalive=1, sub_command='clone-feature', repo='https://github.com/michimussato/OpenStudioLandscapes-Kitsu.git', install=True)
  # [11-29-2026 10:55:42] [CRITICAL]:    [OpenStudioLandscapes.cli] Setting CLI logging to: level WARNING...
  # [11-29-2026 10:55:42] [CRITICAL]:    [OpenStudioLandscapes.cli] CLI logging configured: level (30) WARNING
  # [11-29-2026 10:55:42] [CRITICAL]:    [OpenStudioLandscapes.cli] CLI logging configured: effective level 30
  # [11-29-2026 10:55:46] [CRITICAL]:    [OpenStudioLandscapes.cli] Executing the following command: `pip install --editable /home/michael/git/backup_copy/repos/OpenStudioLandscapes/.features/OpenStudioLandscapes-Kitsu`
  # /nix/store/10dxp0qxqxxsyiljrh2kp0xqhz6arhcx-bash-5.3p15/bin/sh: line 1: pip: command not found
  # [11-29-2026 10:55:46] [CRITICAL]:    [OpenStudioLandscapes.cli] Installation result return code: 127
  # [11-29-2026 10:55:46] [CRITICAL]:    [OpenStudioLandscapes.cli] Installation failed. Install manually as described here:
  # [11-29-2026 10:55:46] [CRITICAL]:    [OpenStudioLandscapes.cli]
  #
  # Install Feature with:
  #         `source /home/michael/git/backup_copy/repos/OpenStudioLandscapes/.venv/bin/activate && pip install --editable /home/michael/git/backup_copy/repos/OpenStudioLandscapes/.features/OpenStudioLandscapes-Kitsu`
  #         In Dagster: 'Reload definitions`.
  #         This will create:
  #         - '~/.config/OpenStudioLandscapes/config-store/OpenStudioLandscapes-Kitsu/config.yml'
  #         Edit this file according to your needs and
  #         see https://github.com/michimussato/OpenStudioLandscapes-Kitsu#default-configuration for more information.
  #
  # [11-29-2026 10:55:46] [CRITICAL]:    [OpenStudioLandscapes.cli] Import test result return code: 0
  # scripts.install-features-repo.exec = ''
  #   openstudiolandscapes clone-feature --repo=https://github.com/michimussato/OpenStudioLandscapes-Kitsu.git --install
  # '';

#  files."./devenv_test/install_features.sh" = {
#    copyMode = "symlink";
#    yaml = {
#      load_from = [
#        {
#          python_module = {
#            module_name = "OpenStudioLandscapes.engine.definitions";
#            location_name = "OpenStudioLandscapes Engine";
#          };
#        }
#      ];
#    };
#  };

#  # .dagster_home_postgres/workspace.yaml
#  files.".dagster_home_postgres/initial_script.sql" = {
#    copyMode = "symlink";
#    # initialScript = ''
#    #   CREATE ROLE postgres WITH LOGIN PASSWORD 'mysecretpassword' CREATEDB;
#    # '';
#    #  # ALTER ROLE postgres WITH LOGIN;
#    #  # CREATE SCHEMA public;
#    #  # GRANT USAGE ON SCHEMA public TO postgres;
#    #  # GRANT CREATE ON SCHEMA public TO postgres;
#    #  # GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO postgres;
#    # '';
#    text = ''
#      CREATE ROLE postgres WITH LOGIN PASSWORD 'mysecretpassword' CREATEDB;
#    '';
#  };

  # https://devenv.sh/services/
  # - https://youtu.be/joIeF6uuMC0?list=PLfdfqqNJDWhcDaR3vzn1PtT2aGrl4UiSk&t=949
  # Test
  # `pg_isready --host localhost --port 5432 --username postgres`
  # `devenv processes up postgres -d`
  # `devenv processes logs postgres`
  # `devenv processes list`
  # `devenv processes down postgres`

  # Todo:
  #  - [ ] Enable PostgreSQL as backend for Dagster
  #  - [ ] Is Docker as a service needed?
  #        - pkgs.docker
  #        - How would we add $USER to the `docker` group?

  scripts.create_openstudiolandscapes_configs_root.exec = ''
    mkdir -p "''${OPENSTUDIOLANDSCAPES__CONFIGSTORE_ROOT}"
  '';

  # https://devenv.sh/basics/
  enterShell = ''
    create_openstudiolandscapes_configs_root
  '';

  # See full reference at https://devenv.sh/reference/options/

  profiles = {

#    # `devenv --profile dagster-mysql-profile up`
#    dagster-mysql-profile.module = {
#      processes = {
#        dagster-mysql = {
#          exec = lib.mkForce "dagster dev --log-level=debug --port=${toString config.processes.dagster-mysql.ports.dagit.value} --workspace=$DAGSTER_WORKSPACE";
#        };
#      };
#      env = {
#        DAGSTER_HOME = config.env.DAGSTER_HOME_MS;
#        DAGSTER_WORKSPACE = config.env.DAGSTER_WORKSPACE_MS;
#      };
#    };

    # `devenv --profile dagster-postgres-profile up`
    dagster-postgres-profile.module = {
      processes = {
        dagster-postgres = {
          exec = lib.mkForce ''
            mkdir -p ''${DAGSTER_HOME}
            install-features-local
            dagster dev --log-level=debug --port=${toString config.processes.dagster-postgres.ports.dagit.value} --workspace="''${DAGSTER_WORKSPACE}"
          '';
        };
      };
      env = {
        DAGSTER_HOME = config.env.DAGSTER_HOME_PG;
        DAGSTER_WORKSPACE = config.env.DAGSTER_WORKSPACE_PG;
      };
    };

    # # `devenv --profile dagster-postgres-profile up`
    # dagster-postgres-noinstall-profile.module = {
    #   processes = {
    #     dagster-postgres = {
    #       exec = lib.mkForce ''
    #         mkdir -p ''${DAGSTER_HOME}
    #         # install-features-local
    #         dagster dev --log-level=debug --port=${toString config.processes.dagster-postgres.ports.dagit.value} --workspace="''${DAGSTER_WORKSPACE}"
    #       '';
    #     };
    #   };
    #   env = {
    #     DAGSTER_HOME = config.env.DAGSTER_HOME_PG;
    #     DAGSTER_WORKSPACE = config.env.DAGSTER_WORKSPACE_PG;
    #   };
    # };

    # `devenv --profile db-postgres-profile up`
    db-postgres-profile.module = {
      services.postgres = {
        enable = true;
        createDatabase = false;  # Create a database named like current user on startup
        initialDatabases = [
          {
            "name" = config.env.POSTGRES_DB;
            "user" = config.env.POSTGRES_USER;
            "pass" = config.env.POSTGRES_PASSWORD;
            # psycopg.errors.InsufficientPrivilege: permission denied for schema public
            # sqlalchemy.exc.ProgrammingError: (psycopg.errors.InsufficientPrivilege) permission denied for schema public
    #        initialSQL = ''
    #          CREATE SCHEMA public;
    #          GRANT USAGE ON SCHEMA public TO postgres;
    #          GRANT CREATE ON SCHEMA public TO postgres;
    #          GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO postgres;
    #        '';
          }
        ];
        package = pkgs.postgresql_17;
        listen_addresses = "*";
        port = 2345;  # This does not work dynamically yet
        # port = 7654;
        initialScript = ''
          ALTER ROLE postgres WITH LOGIN;
          CREATE SCHEMA public;
          GRANT USAGE ON SCHEMA public TO postgres;
          GRANT CREATE ON SCHEMA public TO postgres;
          GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO postgres;
        '';
      };
      env = {
        POSTGRES_USER = config.env.POSTGRES_USER;
        POSTGRES_PASSWORD = config.env.POSTGRES_PASSWORD;
        POSTGRES_DB = config.env.POSTGRES_DB;
      };
    };

#    # `devenv --profile postgres-fullstack up`
#    postgres-fullstack = {
#      extends = [ "dagster-postgres-profile" "db-postgres-profile" ];
#    };

    # `devenv --profile openstudiolandscapes up`
    openstudiolandscapes = {
      extends = [ "dagster-postgres-profile" "db-postgres-profile" ];
    };

    # # to not install features if they already have been installed
    # # - for faster dev
    # openstudiolandscapes-noinstall = {
    #   extends = [ "dagster-postgres-noinstall-profile" "db-postgres-profile" ];
    # };

  };
}

# Todo
#  - [x] make sure that pg port used is reflected
#        dagster.yaml