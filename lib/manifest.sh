read_manifest() {
    local manifest_file="$1"
    local column_count="$2"

    local line columns
    while read -r line <&3 || [[ -n "$line" ]]; do
        [[ -z "$line" || "$line" == "#"* ]] && continue

        read -r -a columns <<< "$line"

        if [[ ${#columns[@]} -ne $column_count ]]; then
            echo "$(basename "$manifest_file") の形式が正しくありません: $line" >&2
            exit 1
        fi

        echo "$line"
    done 3< "$manifest_file"
}

read_os_manifest() {
    local manifest_file="$1"
    local os="$2"
    local column_count="$3"

    local entries
    entries="$(read_manifest "$manifest_file" "$column_count")" || exit 1

    local line columns target_os
    while read -r line <&3; do
        [[ -z "$line" ]] && continue

        read -r -a columns <<< "$line"

        target_os="${columns[column_count - 1]}"

        if [[ "$target_os" == "all" || "$target_os" == "$os" ]]; then
            echo "${columns[*]:0:column_count - 1}"
        fi
    done 3<<< "$entries"
}
