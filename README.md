# dot-files

My dot-files for bash on Mac and Linux.

## Setup

```bash
cd ~ && git clone git@github.com:Olian04/.prelude.git
echo 'source ~/.prelude/entry' >> ~/.bashrc
```

For login shells that do not read `.bashrc`, also add the same line to `~/.bash_profile`.

Enable or disable modules by commenting/uncommenting `source` lines in `~/.prelude/entry`.

## Debug

Missing tools degrade quietly by default. To log skips:

```bash
BASH_PRELUDE_DEBUG=1 source ~/.prelude/entry
# or
export BASH_PRELUDE_DEBUG=1
```

## Tests

```bash
bash tests/test_require.sh
bash tests/test_entry_smoke.sh
bash tests/test_tools_path.sh
bash tests/test_tools_fileinit.sh
bash tests/test_tools_cli.sh
```

## Related repos

- [agent-prelude](https://github.com/Olian04/agent-prelude)
