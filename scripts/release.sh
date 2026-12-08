#!/usr/bin/env bash
# Build a release of the partner-cloud skill.
#
#   scripts/release.sh         check versions, build the skill zip (Claude.ai upload), the Claude Desktop
#                              plugin and the release notes in dist/
#   scripts/release.sh --tag   also create the git tag v<version>; needs everything committed
#
# The version comes from metadata.version in skills/partner-cloud/SKILL.md.
#
# Without vendor.conf the build is generic: partners give their portal URL and Client ID in chat.
# With vendor.conf (a vendor fork) the build is preset for that vendor: the plugin brings the vendor's
# connector, and both builds carry references/preset.md so Claude asks nothing. See vendor.conf.example.
#
# Needs bash, git, zip, sed and awk. On Windows, run it in WSL.
set -euo pipefail

die() { echo "release: $*" >&2; exit 1; }
trim() { local s=$1; s=${s#"${s%%[![:space:]]*}"}; s=${s%"${s##*[![:space:]]}"}; printf '%s' "$s"; }
lower() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }

make_tag=false
case "${1:-}" in
  "") ;;
  --tag) make_tag=true ;;
  *) die "usage: scripts/release.sh [--tag]" ;;
esac

cd "$(dirname "$0")/.."
root=$(pwd)

skill_md=skills/partner-cloud/SKILL.md
version=$(sed -n '2,/^---$/p' "$skill_md" | sed -nE 's/^  version: *"?([^"]+)"?$/\1/p')
[ -n "$version" ] || die "no metadata.version in $skill_md"
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "metadata.version '$version' is not MAJOR.MINOR.PATCH"
tag="v$version"

# Only checked while the Claude Code plugin manifest exists.
if [ -f .claude-plugin/plugin.json ]; then
  plugin=$(sed -nE 's/^ *"version": *"([^"]+)".*/\1/p' .claude-plugin/plugin.json)
  [ "$plugin" = "$version" ] || die "plugin.json version '$plugin' does not match SKILL.md '$version'"
fi

notes=$(awk -v v="$version" '/^## / { found = ($2 == v); next } found' CHANGELOG.md)
[ -n "${notes//[[:space:]]/}" ] || die "CHANGELOG.md has no '## $version' section"

# Vendor preset. KEY=value lines, value bare or in quotes; # starts a comment.
# Not sourced, so it cannot run code.
alias= portal= client_id= mcp_url= env=
if [ -f vendor.conf ]; then
  while IFS= read -r line || [ -n "$line" ]; do
    line=${line#$'\xef\xbb\xbf'}  # UTF-8 byte order mark, e.g. from Notepad
    line=$(trim "${line%$'\r'}")
    case $line in ''|'#'*) continue ;; esac
    [[ $line == *=* ]] || die "vendor.conf: expected KEY=value, got '$line'"
    key=$(trim "${line%%=*}"); val=$(trim "${line#*=}")
    # The value may be bare, "double-quoted" or 'single-quoted', and may be followed by a # comment.
    if [[ $val =~ ^\"([^\"]*)\"[[:space:]]*(#.*)?$ || $val =~ ^\'([^\']*)\'[[:space:]]*(#.*)?$ ]]; then
      val=${BASH_REMATCH[1]}
    elif [[ $val == [\"\']* ]]; then
      die "vendor.conf: $key has an unclosed quote: $val"
    else
      val=$(trim "${val%%[[:space:]]#*}")
    fi
    case $key in
      ALIAS) alias=$val ;;
      PORTAL_URL) portal=$val ;;
      CLIENT_ID) client_id=$val ;;
      MCP_URL) mcp_url=$val ;;
      *) die "vendor.conf: unknown key '$key' (use ALIAS, PORTAL_URL, CLIENT_ID, MCP_URL)" ;;
    esac
  done < vendor.conf
  [[ $alias =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || die "vendor.conf: ALIAS '$alias' must use only a-z, 0-9 and -"
  [[ $client_id =~ ^[A-Za-z0-9._+/=-]+$ ]] || die "vendor.conf: CLIENT_ID is missing or has unexpected characters"
  case $client_id in *example*|*PASTE*) die "vendor.conf: CLIENT_ID is still a placeholder; paste your Consumer Key" ;; esac

  connector="pc-$alias-partner-cloud"
  if [ -n "$mcp_url" ]; then
    # MCP_URL is the connector URL as given. PORTAL_URL is then optional and only used for portal record links.
    [[ $mcp_url =~ ^https://([^/?#\"\\[:space:]]+)/[^\"\\[:space:]]+$ ]] || die "vendor.conf: MCP_URL must look like https://<host>/<path>"
    connector_url=$mcp_url
    case $(lower "${BASH_REMATCH[1]}") in
      api.salesforce.com) env=production ;;
      test.api.salesforce.com) env=sandbox ;;
    esac
    [ -z "$portal" ] || [[ $portal =~ ^https://[^\"\\[:space:]]+$ ]] || die "vendor.conf: PORTAL_URL must start with https://"
  else
    # Same rules as skills/partner-cloud/references/connections.md § URL rules; change both together.
    [[ $portal =~ ^https://([^/?#]+)/([^/?#]+) ]] || die "vendor.conf: PORTAL_URL must look like https://<host>/<site>/s/login (or set MCP_URL)"
    host=$(lower "${BASH_REMATCH[1]}"); site=${BASH_REMATCH[2]}
    if [[ $host =~ ^([a-z0-9-]+--[a-z0-9]+)\.sandbox\.my\.site\.com$ ]]; then
      env=sandbox; api=test.api.salesforce.com; path="${BASH_REMATCH[1]}/sandbox/$site"
      echo "release: warning: the sandbox URL rule is not verified yet" >&2
    elif [[ $host =~ ^([a-z0-9-]+)\.my\.site\.com$ ]]; then
      env=production; api=api.salesforce.com; path="${BASH_REMATCH[1]}/$site"
    else
      die "vendor.conf: PORTAL_URL host '$host' is not a supported my.site.com address (set MCP_URL to use another portal)"
    fi
    [ "$(lower "$site")" != s ] || die "vendor.conf: sites served at the domain root are not supported yet (set MCP_URL to use one)"
    connector_url="https://$api/platform/mcp/v1/p/$path/platform/partner-cloud"
  fi
fi

if git rev-parse -q --verify "refs/tags/$tag" >/dev/null; then
  $make_tag && die "tag $tag already exists; bump metadata.version"
  echo "release: warning: tag $tag already exists; this build may differ from it" >&2
fi

if $make_tag && [ -n "$(git status --porcelain -- .)" ]; then
  die "uncommitted changes; commit them so the tag matches the zip"
fi

# preset.md <bundled: yes|no> <skill dir>
# The environment and portal URL can be unknown when MCP_URL is set; their rows are then left out.
write_preset() {
  local env_row= portal_row=
  [ -n "$env" ] && env_row=$'\n'"| Environment | $env |"
  [ -n "$portal" ] && portal_row=$'\n'"| Portal URL | $portal |"
  cat > "$2/references/preset.md" <<EOF
# Vendor preset

This build is preset for one vendor by \`scripts/release.sh\` from the vendor's \`vendor.conf\`. Use these values as described in \`connections.md\` § Preset.

| Setting | Value |
|---|---|
| Alias | \`$alias\` |$env_row$portal_row
| Client ID | \`$client_id\` |
| Connector name | \`$connector\` |
| Connector URL | $connector_url |
| Connector comes with the plugin | $1 |
EOF
}

name=partner-cloud${alias:+-$alias}
mkdir -p dist
zip_file="dist/$name-$tag.zip"
plugin_file="dist/$name-$tag.plugin"
rm -f "$zip_file" "$plugin_file"
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT

# Claude.ai expects the zip to contain a folder named after the skill.
mkdir "$stage/zip"
cp -R skills/partner-cloud "$stage/zip/partner-cloud"
[ -n "$alias" ] && write_preset no "$stage/zip/partner-cloud"
(cd "$stage/zip" && zip -qr "$root/$zip_file" partner-cloud -x '*.DS_Store')

# A Claude Desktop plugin is a zip of the plugin root: the manifest, its skills and, for a vendor, its connector.
if [ -f .claude-plugin/plugin.json ]; then
  p="$stage/plugin"
  mkdir -p "$p/skills"
  cp -R .claude-plugin "$p/.claude-plugin"
  cp -R skills/partner-cloud "$p/skills/partner-cloud"
  cp README.md "$p/README.md"
  if [ -n "$alias" ]; then
    write_preset yes "$p/skills/partner-cloud"
    sed -E -e 's/^( *"name": *)"partner-cloud"/\1"'"$name"'"/' \
      -e 's/^( *"displayName": *)"Partner Cloud"/\1"Partner Cloud - '"$alias"'"/' \
      .claude-plugin/plugin.json > "$p/.claude-plugin/plugin.json"
    grep -q "\"name\": *\"$name\"" "$p/.claude-plugin/plugin.json" || die "could not set the plugin name in plugin.json"
    grep -q "\"displayName\": *\"Partner Cloud - $alias\"" "$p/.claude-plugin/plugin.json" || die "could not set the plugin displayName in plugin.json"
    cat > "$p/.mcp.json" <<EOF
{
  "mcpServers": {
    "$connector": {
      "type": "http",
      "url": "$connector_url",
      "oauth": { "clientId": "$client_id" }
    }
  }
}
EOF
  fi
  (cd "$p" && zip -qr "$root/$plugin_file" . -x '*.DS_Store')
fi

printf '%s\n' "$notes" > "dist/release-notes-$tag.md"
[ -n "$alias" ] && echo "preset for $alias${env:+ ($env)}: $connector -> $connector_url"
echo "built $zip_file"
[ -f "$plugin_file" ] && echo "built $plugin_file"
echo "notes dist/release-notes-$tag.md"

if $make_tag; then
  git tag -a "$tag" -m "partner-cloud $tag"
  echo "tagged $tag. Push it with: git push origin $tag"
fi
