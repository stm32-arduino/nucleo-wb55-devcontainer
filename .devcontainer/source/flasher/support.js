// Fonctions pures de la page « Téléverser » (P-NUCLEO-WB55).

export function etatWebSerial(nav, estFenetrePrincipale) {
  if (!nav || !nav.serial) return 'absent';
  if (!estFenetrePrincipale) return 'iframe';
  return 'ok';
}

export function etatAccesLecteur(win, estFenetrePrincipale) {
  if (!win || typeof win.showDirectoryPicker !== 'function') return 'absent';
  if (!estFenetrePrincipale) return 'iframe';
  return 'ok';
}

export function messageErreur(err) {
  const name = err?.name || '';
  const msg = err?.message || String(err || '');

  if (name === 'AbortError') {
    return 'Sélection annulée.';
  }
  if (name === 'NotFoundError') {
    if (/no port selected/i.test(msg)) {
      return 'Aucun port série choisi.';
    }
    return `Périphérique introuvable : ${msg}`;
  }
  if (name === 'SecurityError' || name === 'NotAllowedError') {
    if (/permissions policy/i.test(msg)) {
      return 'Ouvrez cette page dans un onglet du navigateur (pas dans le navigateur intégré de VS Code).';
    }
    return 'Accès refusé par le navigateur ou le système : vérifiez les permissions du lecteur NODE_WB55RG ou du port série.';
  }
  if (name === 'NetworkError' || name === 'InvalidStateError') {
    if (/already open|failed to open/i.test(msg)) {
      return 'Port série déjà utilisé par un autre onglet ou un autre logiciel.';
    }
    return `Communication interrompue : ${msg}`;
  }
  return msg || 'Erreur inconnue.';
}

export function resumeProgramme(json) {
  if (!json) {
    return 'Aucun programme compilé : lancez nucleo-compiler.';
  }
  const ko = Math.max(1, Math.round(json.taille / 1024));
  const heure = json.date ? new Date(json.date).toLocaleTimeString('fr-FR') : '';
  return heure
    ? `Programme prêt : ${json.programme} (${ko} Ko, compilé à ${heure})`
    : `Programme prêt : ${json.programme} (${ko} Ko)`;
}
