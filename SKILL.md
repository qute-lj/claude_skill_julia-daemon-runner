---
name: julia-daemon-runner
description: This skill should be used when a user needs to run Julia code through a background daemon process that continuously monitors and executes tasks. It provides a file-based interface for Julia code execution with status monitoring and error handling.
---

# Julia Daemon Runner Skill

This skill provides a background Julia execution system that allows running Julia code through a file-based interface. The system consists of a daemon process that continuously monitors for task files and executes them automatically.

## When to Use This Skill

Use this skill when:
- User needs to run Julia code repeatedly without restarting Julia process each time
- User wants to maintain Julia package state between code executions
- User needs to run computationally intensive Julia tasks in the background
- User wants to execute ITensor or other specialized Julia packages that have long initialization times
- User requests a "persistent Julia process" or "background Julia execution"

## How to Use This Skill

### Step 1: Initialize the Daemon Process

Start the background Julia daemon process using the daemon script:

```bash
julia scripts/julia_daemon.jl
```

The daemon will:
- Start with PID information and current working directory
- Create lock files to prevent multiple instances
- Begin monitoring for `run.jl` task files

### Step 2: Execute Julia Code

To run Julia code, write the code to a `run.jl` file:

```julia
# Example: run.jl
using ITensors
using LinearAlgebra

# Create quantum state
i = Index(2, "qubit")
state = ITensor(i)
state[i=>1] = 1.0
state[i=>2] = 0.0

println("Created quantum state: ", state)
```

The daemon will automatically:
- Detect the new `run.jl` file
- Execute the Julia code
- Provide status feedback and error handling
- Clean up the task file after completion

### Step 3: Monitor Execution

Monitor execution through:
- **Console output**: The daemon prints real-time execution status
- **Flag files**:
  - `running.lock`: Indicates a task is currently executing
  - `completed.flag`: Contains completion timestamp
  - `error.flag`: Contains error information if execution fails

## Reusable Components

### Scripts

- `scripts/julia_daemon.jl`: Main daemon process that monitors and executes Julia tasks
- `scripts/init_daemon.jl`: Helper script to initialize and start the daemon system

### References

- `references/usage_examples.md`: Collection of usage examples and common patterns
- `references/troubleshooting.md`: Guide for common issues and solutions

### Assets

- `assets/templates/`: Code templates for common Julia operations

## Daemon Features

### Error Handling
- Catches and reports execution errors
- Creates error flag files with detailed error information
- Continues running after errors occur

### Status Monitoring
- Real-time task execution feedback
- Timestamp tracking for all operations
- Lock file system to prevent concurrent execution

### Auto-cleanup
- Automatically removes task files after execution
- Manages flag files and locks
- Maintains clean working directory

### Package State Persistence
- Julia packages remain loaded between executions
- Variables can be preserved if needed (modify daemon accordingly)
- Faster execution for repeated tasks

## Common Usage Patterns

1. **ITensor Calculations**: Perfect for ITensor operations where package loading is expensive
2. **Quantum Computing**: Maintain quantum states and operations across multiple executions
3. **Data Processing**: Run long data processing tasks in background
4. **Machine Learning**: Keep ML models loaded for repeated inference
5. **Scientific Computing**: Expensive numerical setups preserved between runs

## Safety Considerations

- The daemon runs with the same permissions as the parent process
- File-based execution means code is written to disk temporarily
- Lock files prevent concurrent execution but not malicious code execution
- Error information is logged to disk files

## Customization

The daemon can be customized by modifying `scripts/julia_daemon.jl`:
- Adjust monitoring frequency (sleep interval)
- Modify file naming conventions
- Add persistence for variables between executions
- Implement additional logging or monitoring features
- Add support for different file-based interfaces