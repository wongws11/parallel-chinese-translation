#!/bin/bash

# translate.sh - Translate text using a local LLM API
# Usage: ./translate.sh [options] <text>
# Options:
#   -s, --source-lang LANG      Source language code (default: 'en')
#   -t, --target-lang LANG      Target language code(s). Can be:
#                               - Single: 'zh-CN'
#                               - Multiple: -t zh-CN -t zh-TW -t zh-HK
#                               - Comma-separated: -t 'zh-CN,zh-TW,zh-HK'
#   -h, --help                  Show this help message

usage() {
    echo "Usage: $0 [options] <text>"
    echo ""
    echo "Options:"
    echo "  -s, --source-lang LANG      Source language code (default: 'en')"
    echo "  -t, --target-lang LANG      Target language code(s). Can be:"
    echo "                              - Single: 'zh-CN'"
    echo "                              - Multiple: -t zh-CN -t zh-TW -t zh-HK"
    echo "                              - Comma-separated: -t 'zh-CN,zh-TW,zh-HK'"
    echo "  -h, --help                  Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 -s en -t zh-CN 'Hello world'"
    echo "  $0 -s en -t zh-CN -t zh-TW -t zh-HK 'Hello world'"
    echo "  $0 -s en -t 'zh-CN,zh-TW,zh-HK' 'Hello world'"
    exit 1
}

# Default values
SOURCE_LANG="en"
TEXT=""
TARGET_LANGS=("zh-HK" "zh-TW" "zh-CN")
TARGETS_SPECIFIED=false

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -s|--source-lang)
            SOURCE_LANG="$2"
            shift 2
            ;;
        -t|--target-lang)
            # Clear defaults on first -t usage
            if [[ "$TARGETS_SPECIFIED" == false ]]; then
                TARGET_LANGS=()
                TARGETS_SPECIFIED=true
            fi
            # Handle comma-separated languages
            if [[ "$2" == *","* ]]; then
                IFS=',' read -ra LANGS <<< "$2"
                TARGET_LANGS+=("${LANGS[@]}")
            else
                TARGET_LANGS+=("$2")
            fi
            shift 2
            ;;
        -h|--help)
            usage
            ;;
        *)
            # Treat as text
            TEXT="$1"
            shift
            ;;
    esac
done

# Check if text is provided
if [[ -z "$TEXT" ]]; then
    echo "Error: text is required"
    echo ""
    usage
fi

# Function to translate to a single language
translate_to_lang() {
    local text="$1"
    local source_lang="$2"
    local target_lang="$3"
    
    # Escape quotes and newlines in text for JSON
    local escaped_text=$(printf '%s' "$text" | jq -Rs .)
    
    local prompt=$(cat <<EOF
user
[{"type": "text", "source_lang_code": "$source_lang", "target_lang_code": "$target_lang", "text": $escaped_text}]
model
EOF
)
    
    # Make the request and stream the response
    local result=""
    while IFS= read -r line; do
        # Skip empty lines
        [[ -z "$line" ]] && continue
        
        # Check if line starts with "data: "
        if [[ "$line" == "data: "* ]]; then
            local json_part="${line#data: }"
            
            # Extract the token using jq
            local token=$(echo "$json_part" | jq -r '.choices[0].text' 2>/dev/null)
            if [[ -n "$token" && "$token" != "null" ]]; then
                printf "%s" "$token"
                result+="$token"
            fi
            
            # Check for finish_reason
            local finish_reason=$(echo "$json_part" | jq -r '.choices[0].finish_reason' 2>/dev/null)
            if [[ -n "$finish_reason" && "$finish_reason" != "null" ]]; then
                break
            fi
        fi
    done < <(curl -s -X POST "http://127.0.0.1:8080/v1/completions" \
        -H "Content-Type: application/json" \
        -d "{
            \"prompt\": $(printf '%s' "$prompt" | jq -Rs .),
            \"temperature\": 0.1,
            \"stop\": [\"\\nuser\", \"<eos>\", \"<end_of_turn>\"],
            \"stream\": true,
            \"max_tokens\": 1024
        }")
    
    printf "\n"  # Final newline
}

# echo "Original Text:"
# echo "$TEXT"
echo ""

# Translate to each target language
for target_lang in "${TARGET_LANGS[@]}"; do
    echo "Translating to $target_lang:"
    translate_to_lang "$TEXT" "$SOURCE_LANG" "$target_lang"
    echo ""
done
