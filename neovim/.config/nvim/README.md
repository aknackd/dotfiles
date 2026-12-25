# Neovim

## Configuration

Neovim can be configured a number of ways through environment variables rather
than constantly editing scripts:

|**Environment Variable**       | **Description**                                               | **Default**      |
|-------------------------------|---------------------------------------------------------------|------------------|
| `NVIM_BACKGROUND`             | Sets the background ("light" or "dark")                       | "dark"           |
| `NVIM_CLIPBOARD_OS_SYNC`      | Sync clipboard between the OS AND Neovim                      | "false"          |
| `NVIM_COLORSCHEME`            | Sets the colorscheme                                          | "catppuccin"     |
| `NVIM_DISABLE_ARROW_KEYS`     | Disable arrow keys in normal mode                             | "false"          |
| `NVIM_LUALINE_DISPLAY_BUFFER_TOKENS` | Show an approximate current-buffer token count in Lualine | "false" |
| `NVIM_LUALINE_BUFFER_TOKENS_MAX_BYTES` | Maximum buffer size to estimate, in bytes | `1048576` |
| `NVIM_LUALINE_BUFFER_TOKENS_CACHE_TTL_SECONDS` | Token estimate cache duration, in seconds | `60` |

### Lualine buffer token estimate

The buffer token estimate is disabled by default. Enable it by setting
`NVIM_LUALINE_DISPLAY_BUFFER_TOKENS` to `yes`, `1`, or `true` (case-insensitive)
before starting Neovim. For example:

```sh
export NVIM_LUALINE_DISPLAY_BUFFER_TOKENS=true
nvim
```

When enabled, Lualine displays an approximate count such as `~500 tkns`. This
is a dependency-free heuristic based on roughly four characters per token; it
does not run OpenAI's `tiktoken` tokenizer, so results can vary, especially for
code and non-English text. The count is cached per buffer and recalculated at
most once per cache-TTL interval (60 seconds by default). By default, it is
hidden for buffers larger than 1,048,576 bytes (1 MiB) and for Oil.nvim,
terminal, binary-mode, and other non-standard buffers.
Use `:LualineRefreshBufferTokens` to recalculate the current buffer immediately,
without waiting for the cache to expire. Integrations can trigger the same
refresh with `:doautocmd User LualineRefreshBufferTokens`.

Set `NVIM_LUALINE_BUFFER_TOKENS_MAX_BYTES` to a non-negative integer before
starting Neovim to change the size limit. For example, set it to `2097152` for
a 2 MiB limit. An unset or invalid value uses the 1 MiB default; `0` hides
estimates for all non-empty buffers.

Set `NVIM_LUALINE_BUFFER_TOKENS_CACHE_TTL_SECONDS` to a positive integer before
starting Neovim to change how often the estimate is recalculated. Unset,
non-positive, or invalid values use the 60-second default.
