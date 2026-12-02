import assert from 'node:assert/strict';
import test from 'node:test';
import { TamponLignes } from '../.devcontainer/source/flasher/console.js';
import {
  etatAccesLecteur,
  etatWebSerial,
  messageErreur,
  resumeProgramme,
} from '../.devcontainer/source/flasher/support.js';

test('TamponLignes : lignes complètes et borne 2000', () => {
  const t = new TamponLignes(3);
  assert.deepEqual(t.ajouter('a\nb'), ['a']);
  assert.deepEqual(t.ajouter('c\nd\ne\nf\n'), ['bc', 'd', 'e', 'f']);
  assert.deepEqual(t.lignes, ['d', 'e', 'f']);
  t.vider();
  assert.deepEqual(t.lignes, []);
});

test('etatWebSerial et etatAccesLecteur', () => {
  assert.equal(etatWebSerial({}, true), 'absent');
  assert.equal(etatWebSerial({ serial: {} }, false), 'iframe');
  assert.equal(etatWebSerial({ serial: {} }, true), 'ok');

  assert.equal(etatAccesLecteur({}, true), 'absent');
  assert.equal(etatAccesLecteur({ showDirectoryPicker: () => {} }, false), 'iframe');
  assert.equal(etatAccesLecteur({ showDirectoryPicker: () => {} }, true), 'ok');
});

test('messageErreur et resumeProgramme', () => {
  assert.match(messageErreur({ name: 'AbortError' }), /annulée/);
  assert.match(messageErreur({ name: 'NotFoundError', message: 'No port selected.' }), /Aucun port/);
  assert.match(resumeProgramme(null), /nucleo-compiler/);
  assert.match(resumeProgramme({ programme: 'src', date: '2026-12-02T10:00:00Z', taille: 20480 }), /20 Ko/);
});
