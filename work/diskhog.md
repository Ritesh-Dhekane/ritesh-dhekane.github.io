# diskhog

> Shows what fills your disk and finds exact duplicate files. One small program that never deletes anything.

- Built by: [Ritesh Dhekane](https://ritesh-dhekane.github.io/)
- Status: Open source
- Role: Solo developer
- Built with: Rust
- Type: Tools, Open source

- [Project page](https://ritesh-dhekane.github.io/work/diskhog)
- [Source code](https://github.com/Ritesh-Dhekane/diskhog)

Problem: The disk is full and nobody knows why.

## The problem

Disks fill up with old build folders and second copies, and it is hard to see which.

## What I built

- **Scan:** the biggest folders and files, and a total for known space-eaters such as `node_modules`, `target` and caches.
- **Duplicates:** files with identical content, and how much space the extra copies take.
- **JSON output:** for use in scripts.

## Interesting parts

- **Read only.** It never deletes, moves or changes a file. What to do is up to you.
- **Nothing is hidden.** Files it could not read are counted and listed.

## Good to know

The code is public under the MIT licence. Build it with Cargo.
