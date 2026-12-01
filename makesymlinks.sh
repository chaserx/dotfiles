#!/bin/bash
############################
# .make.sh
# This script creates symlinks from the home directory to any desired dotfiles in ~/dotfiles
############################

########## Variables

dir=~/.dotfiles                    # dotfiles directory
olddir=~/dotfiles_old             # old dotfiles backup directory
files="bashrc profile bash_profile vimrc vim zshrc inputrc irbrc gitignore_global gitconfig tmux.conf"    # list of files/folders to symlink in homedir

##########

# create dotfiles_old in homedir
echo "Creating $olddir for backup of any existing dotfiles in ~"
mkdir -p $olddir
echo "...done"

# change to the dotfiles directory
echo "Changing to the $dir directory"
cd $dir
echo "...done"

# move any existing dotfiles in homedir to dotfiles_old directory, then create symlinks
for file in $files; do
    echo "Moving any existing dotfiles from ~ to $olddir"
    mv ~/.$file ~/dotfiles_old/
    echo "Creating symlink to $file in home directory."
    ln -s $dir/$file ~/.$file
done

########## ~/.config

# files/folders in $dir/config to symlink into ~/.config
config_files="nvim ghostty zellij yazi starship.toml"

mkdir -p ~/.config $olddir/config

for file in $config_files; do
    target=~/.config/$file
    # already linked to this repo: nothing to do
    if [ -L "$target" ] && [ "$(readlink "$target")" = "$dir/config/$file" ]; then
        echo "~/.config/$file is already linked."
        continue
    fi
    # back up anything already there, then link
    if [ -e "$target" ] || [ -L "$target" ]; then
        echo "Moving existing ~/.config/$file to $olddir/config"
        mv "$target" "$olddir/config/"
    fi
    echo "Creating symlink to $file in ~/.config."
    ln -s "$dir/config/$file" "$target"
done
