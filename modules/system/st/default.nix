{
  lib,
  pkgs,
  settings,
  ...
}: let
  stPatch = pkgs.writeShellScriptBin "st-patch" ''
    set -euo pipefail

    HOST=$(${pkgs.nettools}/bin/hostname)
    case "$HOST" in
      desktop|thinkpad) ;;
      *)
        echo "Error: Unsupported hostname '$HOST'. Expected 'desktop' or 'thinkpad'."
        exit 1
        ;;
    esac

    ST_DIR="$HOME/nixdots/modules/system/st"
    WORK_DIR="/tmp/st-work"
    CONFIG_H="$HOME/nixdots/hosts/$HOST/st.h"
    COMBINED_PATCH="$ST_DIR/patches/combined.patch"

    case "''${1:-}" in
      init)
        rm -rf "$WORK_DIR" && mkdir -p "$WORK_DIR"
        mkdir -p "$ST_DIR/patches"

        # Pull raw upstream source from nixpkgs input directly so broken local patches don't block init
        SRC_PATH=$(nix build --no-link --print-out-paths "$HOME/nixdots#nixosConfigurations.$HOST.pkgs.st.src")
        cp -r "$SRC_PATH" "$WORK_DIR/source"
        chmod -R u+w "$WORK_DIR/source"
        cd "$WORK_DIR/source"

        ${pkgs.git}/bin/git init -q
        ${pkgs.git}/bin/git config user.email "st-patch@local"
        ${pkgs.git}/bin/git config user.name "st-patch"
        ${pkgs.git}/bin/git add .
        ${pkgs.git}/bin/git commit -q -m "base"

        if [ -f "$COMBINED_PATCH" ] && [ -s "$COMBINED_PATCH" ]; then
          ${pkgs.git}/bin/git apply "$COMBINED_PATCH"
          ${pkgs.git}/bin/git add -A
          ${pkgs.git}/bin/git commit -q -m "existing patches"
        fi

        if [ -n "''${2:-}" ]; then
          PATCH_FILE=$(realpath "$2")
          echo "Applying $PATCH_FILE..."
          ${pkgs.git}/bin/git apply --reject "$PATCH_FILE" || true
        fi

        echo "Workbench ready at: $WORK_DIR/source (using st.h)"
        ;;

      build)
        cd "$WORK_DIR/source"
        if [ ! -f "$CONFIG_H" ]; then
          echo "Error: $CONFIG_H not found."
          exit 1
        fi
        cp -f "$CONFIG_H" config.h

        nix develop "$HOME/nixdots#nixosConfigurations.$HOST.pkgs.st" \
          --command bash -c 'make clean st'
        echo "Build succeeded against st.h! Run 'st-patch save' to export combined.patch."
        ;;

      save)
        cd "$WORK_DIR/source"
        rm -f st *.o config.h *.rej *.orig
        ${pkgs.git}/bin/git add -A
        BASE_COMMIT=$(${pkgs.git}/bin/git rev-list --max-parents=0 HEAD)
        ${pkgs.git}/bin/git diff "$BASE_COMMIT" > "$COMBINED_PATCH"

        for f in "$COMBINED_PATCH" "$HOME/nixdots/hosts/desktop/st.h" "$HOME/nixdots/hosts/thinkpad/st.h"; do
          [ -f "$f" ] && ${pkgs.git}/bin/git -C "$HOME/nixdots" add "$f"
        done
        echo "Saved $COMBINED_PATCH and staged available host headers."
        ;;

      *)
        echo "Usage: st-patch <init [new.patch] | build | save>"
        exit 1
        ;;
    esac
  '';
in {
  nixpkgs.overlays = [
    (final: prev: {
      st = prev.st.override {
        stdenv = prev.stdenvAdapters.useMoldLinker prev.stdenv;
        conf = builtins.readFile settings.stConfigH;
        patches = lib.optional (builtins.pathExists ./patches/combined.patch) ./patches/combined.patch;
      };
    })
  ];

  environment.systemPackages = [
    pkgs.st
    stPatch
  ];
}
