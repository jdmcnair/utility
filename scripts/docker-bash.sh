#!/bin/bash

# Script to list running Docker containers and allow user to select one to access its shell

echo "Listing Docker containers..."

# Get all running containers
containers=$(docker ps --format "{{.ID}}|{{.Names}}|{{.Image}}|{{.Status}}")

# Check if there are any running containers
if [ -z "$containers" ]; then
  echo "No running containers found."
  exit 1
fi

# Display containers with numbers for selection
echo
echo "Running Docker Containers:"
echo "-----------------------------------------"
printf "%-4s %-15s %-25s %-25s %s\n" "NUM" "CONTAINER ID" "NAME" "IMAGE" "STATUS"
echo "-----------------------------------------"

# Counter for container numbering
i=1
# Array to store container IDs
declare -a container_ids

# Process and display each container
while IFS='|' read -r id name image status; do
  printf "%-4s %-15s %-25s %-25s %s\n" "$i" "$id" "$name" "$image" "$status"
  container_ids[$i]=$id
  ((i++))
done <<< "$containers"

# Prompt user for selection
echo
read -p "Enter the number of the container to access (1-$((i-1))): " selection

# Validate selection
if ! [[ "$selection" =~ ^[0-9]+$ ]] || [ "$selection" -lt 1 ] || [ "$selection" -ge "$i" ]; then
  echo "Invalid selection: $selection"
  exit 1
fi

# Get the selected container ID
selected_container=${container_ids[$selection]}

# Try bash first, fall back to sh if bash is not available
echo "Opening shell in container $selected_container..."
if docker exec -it "$selected_container" which bash >/dev/null 2>&1; then
  docker exec -it "$selected_container" bash
else
  echo "Bash not found in container, using sh instead..."
  docker exec -it "$selected_container" sh
fi