![logo128.png](media/images/logo128.png)

---

<!-- TOC -->
* [`devenv` OpenStudioLandscapes](#devenv-openstudiolandscapes)
  * [Run full stack](#run-full-stack)
    * [For faster dev](#for-faster-dev)
  * [Install Feature](#install-feature)
<!-- TOC -->

---

# `devenv` OpenStudioLandscapes

```
devenv: /[...]/OpenStudioLandscapes is not allowed. Run 'devenv allow' to trust this directory.
```

```shell
devenv allow
```

## Run full stack

```shell
devenv --profile openstudiolandscapes up
```

### For faster dev

Does not work yet
-> Ah yes, `venv` lives in a different profile...
```shell
devenv --profile openstudiolandscapes-noinstall up
```

---

Run OpenStudioLandscapes the old way:

```shell
devenv shell
openstudiolandscapes \
    --config-store="/home/michael/git/backup_copy/repos/OpenStudioLandscapes/devenv_test/config" \
    --landscapes-root="/home/michael/git/backup_copy/repos/OpenStudioLandscapes/devenv_test/landscapes" \
    --logs-root="/home/michael/git/backup_copy/repos/OpenStudioLandscapes/devenv_test/logs" \
    --skip-update-check \
    --verbosity=DEBUG
```

However, this also starts a Postgres instance by itself through `nox`:

```
    result: subprocess.CompletedProcess = subprocess.run(
        [
            shutil.which("nox"),
            "--sessions",
            "dagster_postgres_up_detach",
            "dagster_postgres",
        ],
        # stdout=subprocess.PIPE,
        # stderr=subprocess.PIPE,
        shell=False,
    )
```

Deconstructing the command:

1. Start Postgres via `devenv` (Postgres **only**):
   ```shell
   devenv --profile db-postgres-profile up
   ```
   
2. Start OpenStudioLandscapes in `devenv shell`:
   > [!WARNING]
   > 
   > ```shell
   > dagster._core.errors.DagsterInvariantViolationError: $DAGSTER_HOME "/home/michael/git/backup_copy/repos/OpenStudioLandscapes/devenv_test/dagster_home/postgres" is not a directory or does not exist. Dagster requires this environ
   > ment variable to be set to an existing directory in your filesystem
   > ```
   ```shell
   # export DAGSTER_HOME="/home/michael/git/backup_copy/repos/OpenStudioLandscapes/.dagster_home/.postgres"
   dagster dev \
       --workspace="/home/michael/git/backup_copy/repos/OpenStudioLandscapes/workspace.yaml" \
       --host="0.0.0.0"
   ```
   
   > [!NOTE]
   > 
   > Bug in OpenStudioLandscapes if not Feature
   > is installed: 
   > ```
   > dagster._core.errors.DagsterInvalidDefinitionError: Input asset '["OpenStudioLandscapes_dummy", "feature_out_v2"]' for asset '["ComposeScopes", "ComposeScope_dummy_compose_scope", "features_in"]' is not produced by any of the provided asset ops and is not one of the provided sources.
   > 
   >   File "/home/michael/git/backup_copy/repos/OpenStudioLandscapes/.devenv/state/venv/lib/python3.11/site-packages/dagster/_grpc/server.py", line 417, in __init__
   >     self._loaded_repositories: Optional[LoadedRepositories] = LoadedRepositories(
   >                                                               ^^^^^^^^^^^^^^^^^^^
   >   File "/home/michael/git/backup_copy/repos/OpenStudioLandscapes/.devenv/state/venv/lib/python3.11/site-packages/dagster/_grpc/server.py", line 271, in __init__
   >     repo_def = recon_repo.get_definition()
   >                ^^^^^^^^^^^^^^^^^^^^^^^^^^^
   >   File "/home/michael/git/backup_copy/repos/OpenStudioLandscapes/.devenv/state/venv/lib/python3.11/site-packages/dagster/_core/definitions/reconstruct.py", line 111, in get_definition
   >     return reconstruct_repository_def_from_pointer(self.pointer, self.repository_load_data)
   >            ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
   >   File "/home/michael/git/backup_copy/repos/OpenStudioLandscapes/.devenv/state/venv/lib/python3.11/site-packages/dagster/_core/definitions/reconstruct.py", line 798, in reconstruct_repository_def_from_pointer
   >     repo_def = _repository_def_from_target_def_inner(
   >                ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
   >   File "/home/michael/git/backup_copy/repos/OpenStudioLandscapes/.devenv/state/venv/lib/python3.11/site-packages/dagster/_core/definitions/reconstruct.py", line 708, in _repository_def_from_target_def_inner
   >     return target.get_repository_def()
   >            ^^^^^^^^^^^^^^^^^^^^^^^^^^^
   >   File "/home/michael/git/backup_copy/repos/OpenStudioLandscapes/.devenv/state/venv/lib/python3.11/site-packages/dagster/_utils/cached_method.py", line 135, in _cached_method_wrapper
   >     result = method(self, *args, **kwargs)
   >              ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
   >   File "/home/michael/git/backup_copy/repos/OpenStudioLandscapes/.devenv/state/venv/lib/python3.11/site-packages/dagster/_core/definitions/definitions_class.py", line 572, in get_repository_def
   >     return _create_repository_using_definitions_args(
   >            ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
   >   File "/home/michael/git/backup_copy/repos/OpenStudioLandscapes/.devenv/state/venv/lib/python3.11/site-packages/dagster/_core/definitions/definitions_class.py", line 278, in _create_repository_using_definitions_args
   >     @repository(
   >      ^^^^^^^^^^^
   >   File "/home/michael/git/backup_copy/repos/OpenStudioLandscapes/.devenv/state/venv/lib/python3.11/site-packages/dagster/_core/definitions/decorators/repository_decorator.py", line 146, in __call__
   >     repository_data = CachingRepositoryData.from_list(
   >                       ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
   >   File "/home/michael/git/backup_copy/repos/OpenStudioLandscapes/.devenv/state/venv/lib/python3.11/site-packages/dagster/_core/definitions/repository_definition/repository_data.py", line 380, in from_list
   >     return build_caching_repository_data_from_list(
   >            ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
   >   File "/home/michael/git/backup_copy/repos/OpenStudioLandscapes/.devenv/state/venv/lib/python3.11/site-packages/dagster/_core/definitions/repository_definition/repository_data_builder.py", line 309, in build_caching_repository_data_from_list
   >     asset_graph = AssetGraph.from_assets(
   >                   ^^^^^^^^^^^^^^^^^^^^^^^
   >   File "/home/michael/git/backup_copy/repos/OpenStudioLandscapes/.devenv/state/venv/lib/python3.11/site-packages/dagster/_core/definitions/asset_graph.py", line 250, in from_assets
   >     assets_defs = cls.normalize_assets(assets)
   >                   ^^^^^^^^^^^^^^^^^^^^^^^^^^^^
   >   File "/home/michael/git/backup_copy/repos/OpenStudioLandscapes/.devenv/state/venv/lib/python3.11/site-packages/dagster/_core/definitions/asset_graph.py", line 206, in normalize_assets
   >     resolved_deps = ResolvedAssetDependencies(assets_defs, [])
   >                     ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
   >   File "/home/michael/git/backup_copy/repos/OpenStudioLandscapes/.devenv/state/venv/lib/python3.11/site-packages/dagster/_core/definitions/resolved_asset_deps.py", line 24, in __init__
   >     self._deps_by_assets_def_id = resolve_assets_def_deps(assets_defs, source_assets)
   >                                   ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
   >   File "/home/michael/git/backup_copy/repos/OpenStudioLandscapes/.devenv/state/venv/lib/python3.11/site-packages/dagster/_core/definitions/resolved_asset_deps.py", line 207, in resolve_assets_def_deps
   >     raise DagsterInvalidDefinitionError(msg)
   > ```
   > 
   > So, [install at least one Feature](#install-feature) for now.

## Install Feature

```shell
#pushd /home/michael/git/backup_copy/repos/OpenStudioLandscapes/.features
#for d in ./*
for d in /home/michael/git/backup_copy/repos/OpenStudioLandscapes/.features/*
do
  echo "Installing \"$(basename ${d})\"..." 
  uv pip install --editable "${d}"
  echo "Done."
done
#popd
```

Start fresh

```shell
exit  # of devenv
sudo rm -rf /home/michael/git/backup_copy/repos/OpenStudioLandscapes/.devenv
devenv shell
```

With Features installed into the current `venv`,
the [full OpenStudioLandscapes `devenv` stack](#run-full-stack) 
also works.
-> Not yet. `devenv` creates individual `venv`s for
its profiles.

