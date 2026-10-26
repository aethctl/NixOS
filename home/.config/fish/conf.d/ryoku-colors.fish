# Ryoku palette for fish and fzf. Rendered by the theme daemon; do not edit.
#
# Dropped straight into conf.d, which fish sources on its own, so nothing in the
# shipped config has to include it. Your ~/.config/fish/user.fish loads last and
# still wins.

# Syntax highlighting.
set -g fish_color_normal e0e2e8
set -g fish_color_command 9ccbfb
set -g fish_color_keyword d4bee6
set -g fish_color_quote b9c8da
set -g fish_color_redirection c2c7cf
set -g fish_color_end d4bee6
set -g fish_color_error ffb4ab
set -g fish_color_param e0e2e8
set -g fish_color_comment c2c7cf
set -g fish_color_selection --background=104a73
set -g fish_color_operator d4bee6
set -g fish_color_escape b9c8da
set -g fish_color_autosuggestion c2c7cf
set -g fish_color_cancel ffb4ab
set -g fish_color_search_match --background=104a73
set -g fish_color_valid_path --underline

# Completion pager.
set -g fish_pager_color_progress c2c7cf
set -g fish_pager_color_prefix 9ccbfb
set -g fish_pager_color_completion e0e2e8
set -g fish_pager_color_description c2c7cf
set -g fish_pager_color_selected_background --background=104a73

# fzf takes the same palette, so Ctrl-R and Ctrl-T match the terminal they open
# in. Appended to whatever options are already set rather than replacing them.
set -gx FZF_DEFAULT_OPTS "$FZF_DEFAULT_OPTS \
--color=fg:#e0e2e8,bg:-1,hl:#9ccbfb \
--color=fg+:#e0e2e8,bg+:#104a73,hl+:#9ccbfb \
--color=info:#b9c8da,prompt:#9ccbfb,pointer:#d4bee6 \
--color=marker:#d4bee6,spinner:#b9c8da,header:#c2c7cf \
--color=border:#42474e"
