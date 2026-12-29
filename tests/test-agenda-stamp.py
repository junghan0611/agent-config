#!/usr/bin/env python3
"""Agenda writer regressions with an isolated HOME (Linux / GNU date and flock)."""

import fcntl
import os
import subprocess
import tempfile
import unittest
from pathlib import Path


STAMP = Path(__file__).resolve().parents[1] / 'skills/agenda/scripts/agenda-stamp.sh'


class AgendaStampTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory(prefix='agenda-stamp-test-')
        self.addCleanup(temp.cleanup)
        self.home = Path(temp.name)
        self.agenda = self.home / 'org/botlog/agenda'
        self.agenda.mkdir(parents=True)
        self.env = dict(os.environ, HOME=temp.name, TMPDIR=temp.name, LC_ALL='C.UTF-8')
        for key in ('AGENDA_FILE', 'BASH_ENV', 'POSIXLY_CORRECT'):
            self.env.pop(key, None)

    def stamp(self, *args, target=None, shell='exec bash "$@"', stdout=subprocess.PIPE):
        env = dict(self.env)
        if target is not None:
            env['AGENDA_FILE'] = str(target)
        return subprocess.run(
            ['bash', '-c', shell, '_', STAMP, *args], env=env,
            stdout=stdout, stderr=subprocess.PIPE, text=True, timeout=5,
        )

    def seed(self, name='base__agenda_desk.org'):
        path = self.agenda / name
        path.write_text('#+title: Base\n\n* 2025\n' + 'PREVIOUS-DATA\n' * 500)
        return path

    def test_failed_replacement_keeps_all_previous_bytes(self):
        path = self.seed()
        before = path.read_bytes()
        result = self.stamp('NEW', 'demo', 'desk', shell='trap "" XFSZ; ulimit -f 1; exec bash "$@"')
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('File too large', result.stderr)
        self.assertEqual(path.read_bytes(), before)
        self.assertEqual(list(self.agenda.iterdir()), [path])

    def test_failed_creation_leaves_no_agenda(self):
        # Limit only Python so the invocation reaches the agenda write even for a large entry.
        path = self.home / 'large-body'
        path.write_text('NEW-DATA\n' * 500)
        result = self.stamp(
            'FIRST', 'demo', 'desk', '--body-file', path,
            shell='python3() (trap "" XFSZ; ulimit -f 1; exec python3 "$@"); export -f python3; exec bash "$@"',
        )
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('File too large', result.stderr)
        self.assertEqual(list(self.agenda.iterdir()), [])
        self.assertNotIn('Created:', result.stderr)

    def test_lost_stdout_does_not_turn_success_into_retry(self):
        path = self.seed()
        with open('/dev/full', 'w') as full:
            result = self.stamp('RECEIPT', 'demo', 'desk', stdout=full)
        self.assertEqual(path.read_text().count('**** RECEIPT :demo:'), 1)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn('agenda-written:', result.stderr)

    def test_closed_stdout_keeps_success(self):
        path = self.seed()
        for shell in ('exec bash "$@" >&-', 'exec bash "$@" >&- 2>&-'):
            with self.subTest(shell=shell):
                before = path.read_text().count('**** CLOSED :demo:')
                result = self.stamp('CLOSED', 'demo', 'desk', shell=shell)
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertEqual(path.read_text().count('**** CLOSED :demo:'), before + 1)

    def test_multiple_matches_require_explicit_target(self):
        shared, other = self.seed(), self.seed('other__agenda_desk.org')
        before = [path.read_bytes() for path in (shared, other)]
        result = self.stamp('AMBIGUOUS', 'demo', 'desk')
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('agenda-ambiguous:', result.stderr)
        self.assertEqual([path.read_bytes() for path in (shared, other)], before)
        result = self.stamp('EXPLICIT', 'demo', 'desk', target=shared)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn('**** EXPLICIT :demo:', shared.read_text())
        self.assertEqual(other.read_bytes(), before[1])

    def test_symlink_and_existing_mode_survive(self):
        target = self.home / 'elsewhere.org'
        target.write_text('#+title: Base\n')
        target.chmod(0o640)
        path = self.agenda / 'link__agenda_desk.org'
        path.symlink_to(os.path.relpath(target, path.parent))
        for title, override in (('DEFAULT-LINK', None), ('EXPLICIT-LINK', path)):
            with self.subTest(title=title):
                result = self.stamp(title, 'demo', 'desk', target=override)
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertTrue(path.is_symlink())
                self.assertEqual(path.resolve(), target.resolve())
                self.assertEqual(target.stat().st_mode & 0o777, 0o640)
                self.assertIn(f'**** {title} :demo:', target.read_text())
        self.assertEqual(list(self.agenda.iterdir()), [path])

    def test_dangling_symlink_is_not_replaced_or_bypassed(self):
        path = self.agenda / 'dangling__agenda_desk.org'
        path.symlink_to('not-there.org')
        for override in (None, path):
            with self.subTest(override=override):
                result = self.stamp('DANGLING', 'demo', 'desk', target=override)
                self.assertNotEqual(result.returncode, 0)
                self.assertTrue(path.is_symlink())
                self.assertEqual(list(self.agenda.iterdir()), [path])

    def test_midnight_uses_one_kst_snapshot(self):
        result = self.stamp('MIDNIGHT', 'demo', 'desk', shell='''
            date() {
                if [[ -e $HOME/tick ]]; then instant='2026-12-31 15:00:00 UTC';
                else instant='2026-12-31 14:59:59 UTC'; fi
                printf '.\\n' >> "$HOME/tick"
                command date --date="$instant" "$@"
            }
            export -f date
            exec bash "$@"
        ''')
        self.assertEqual(result.returncode, 0, result.stderr)
        [path] = self.agenda.iterdir()
        self.assertIn('20261231T235959', path.name)
        self.assertIn('#+identifier: 20261231T235959\n', path.read_text())
        self.assertIn('* 2026\n** 2026-12 December\n*** 2026-12-31 Thursday\n', path.read_text())
        self.assertIn('<2026-12-31 Thu 23:59>', result.stdout)
        self.assertEqual((self.home / 'tick').read_text(), '.\n')

    def test_busy_never_writes_even_with_explicit_target(self):
        path = self.seed()
        before = path.read_bytes()
        lock = self.home / '.local/state/agent-config/agenda-stamp.lock'
        lock.parent.mkdir(parents=True)
        with lock.open('a') as held:
            fcntl.flock(held, fcntl.LOCK_EX)
            for target in (None, path):
                with self.subTest(target=target):
                    result = self.stamp('BUSY', 'demo', 'desk', target=target)
                    self.assertEqual(result.returncode, 75)
                    self.assertIn('agenda-busy:', result.stderr)
                    self.assertEqual(result.stdout, '')
                    self.assertEqual(path.read_bytes(), before)
        self.assertEqual(self.stamp('BUSY', 'demo', 'desk').returncode, 0)
        self.assertEqual(path.read_text().count('**** BUSY :demo:'), 1)


if __name__ == '__main__':
    unittest.main()
