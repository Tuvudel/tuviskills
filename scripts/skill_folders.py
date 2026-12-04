"""List repository-visible personal skill files and their indexed line endings."""
import os
import subprocess


def git_result(root, *args):
    result = subprocess.run(['git', '-C', str(root), *args], capture_output=True)
    if result.returncode != 0:
        detail = result.stderr.decode('utf-8', errors='replace').strip()
        raise RuntimeError('git ' + ' '.join(args) + ' failed: ' + detail)
    return result.stdout


def repository_skill_files(root, skills_dir):
    root = root.resolve()
    skills_dir = skills_dir.resolve()
    output = git_result(root, 'ls-files', '--cached', '--others', '--exclude-standard', '-z', '--', 'skills')
    folders_by_name = {folder.name: folder for folder in skills_dir.iterdir() if folder.is_dir()}
    files_by_folder = {}
    for entry in output.split(b'\0'):
        if not entry.startswith(b'skills/'):
            continue
        folder_name = os.fsdecode(entry[len(b'skills/'):].split(b'/', 1)[0])
        folder = folders_by_name.get(folder_name)
        if folder is not None:
            files_by_folder.setdefault(folder, []).append(root / os.fsdecode(entry))

    return {
        folder: sorted(files_by_folder[folder], key=lambda path: path.relative_to(folder).as_posix())
        for folder in sorted(folders_by_name.values(), key=lambda path: path.name)
        if folder in files_by_folder
    }


def repository_index_eols(root):
    output = git_result(root.resolve(), 'ls-files', '--eol', '-z', '--', 'skills')
    eols = {}
    for record in output.split(b'\0'):
        if not record:
            continue
        metadata, path = record.split(b'\t', 1)
        eols[os.fsdecode(path)] = metadata.split()[0].decode('ascii')
    return eols


def autocrlf_enabled(root):
    result = subprocess.run(
        ['git', '-C', str(root.resolve()), 'config', '--get', 'core.autocrlf'],
        capture_output=True,
    )
    if result.returncode == 1:
        return False
    if result.returncode != 0:
        detail = result.stderr.decode('utf-8', errors='replace').strip()
        raise RuntimeError('git config core.autocrlf failed: ' + detail)
    return result.stdout.strip().lower() in (b'true', b'1', b'yes', b'on', b'input')