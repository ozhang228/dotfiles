if status is-login
    set -l cache_dir $HOME/.cache
    set -q XDG_CACHE_HOME; and set cache_dir $XDG_CACHE_HOME
    set -l last_run_file $cache_dir/dotfiles-doctor-last-run
    set -l today (date +%F)
    set -l last_run
    test -f $last_run_file; and read last_run <$last_run_file

    if test "$last_run" != "$today"
        mkdir -p $cache_dir
        echo $today >$last_run_file
        $HOME/dotfiles/setup/.venv/bin/python $HOME/dotfiles/setup/main.py --check --quiet
    end
end
