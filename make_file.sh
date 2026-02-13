#!/bin/bash

echo "Enter start value for file naming:"
read start

echo "Enter end value for file naming:"
read end

for ((i=start; i<=end; i++)); do
  touch "backend_$i.md"
done

echo "$((end - start + 1)) files created."

# End of make_file.sh