render_progress_bar() {
    local percentage="$1"

    local width=10
    local filled=$((percentage * width / 100))
    local bar=""

    local index
    for ((index = 0; index < width; index++)); do
        if ((index < filled)); then
            bar+="█"
        else
            bar+="░"
        fi
    done

    echo "$bar"
}
