import { TamponLignes } from './console.js';
import {
  etatAccesLecteur,
  etatWebSerial,
  messageErreur,
  resumeProgramme,
} from './support.js';

const elResume = document.getElementById('resume');
const elStatutFlash = document.getElementById('statut-flash');
const elStatutSerie = document.getElementById('statut-serie');
const elEncart = document.getElementById('encart-navigateur');
const btnChoisirLecteur = document.getElementById('btn-lecteur');
const btnTeleverser = document.getElementById('btn-televerser');
const btnTelecharger = document.getElementById('btn-telecharger');
const btnConnecterSerie = document.getElementById('btn-serie-connecter');
const btnDeconnecterSerie = document.getElementById('btn-serie-deconnecter');
const btnEffacer = document.getElementById('btn-effacer');
const selDebit = document.getElementById('debit');
const elConsole = document.getElementById('console');
const formEnvoi = document.getElementById('form-envoi');
const inputEnvoi = document.getElementById('input-envoi');

const tampon = new TamponLignes(2000);
let programme = null;
let dossierLecteur = null;
let portSerie = null;
let lecteurSerie = null;
let ecrivainSerie = null;
let lectureActive = false;

const estPrincipale = window.top === window.self;
const capLecteur = etatAccesLecteur(window, estPrincipale);
const capSerie = etatWebSerial(navigator, estPrincipale);

if (capLecteur !== 'ok' || capSerie !== 'ok') {
  elEncart.hidden = false;
  if (capLecteur === 'iframe' || capSerie === 'iframe') {
    elEncart.textContent =
      'Ouvrez cette page dans un onglet de Chrome ou d’Edge (pas dans le navigateur intégré de VS Code) pour la copie directe et la console série.';
  } else {
    elEncart.textContent =
      'Ce navigateur ne prend pas en charge l’accès direct au lecteur ou au port série : utilisez « Télécharger firmware.bin » puis glissez le fichier sur le lecteur NODE_WB55RG (Chrome ou Edge conseillé pour la console série).';
  }
}

if (capLecteur !== 'ok') {
  btnChoisirLecteur.disabled = true;
}
if (capSerie !== 'ok') {
  btnConnecterSerie.disabled = true;
}

function majBoutons() {
  btnTeleverser.disabled = !programme || !dossierLecteur;
  btnTelecharger.classList.toggle('desactive', !programme);
  btnTelecharger.setAttribute('aria-disabled', String(!programme));
  btnConnecterSerie.disabled = capSerie !== 'ok' || Boolean(portSerie);
  btnDeconnecterSerie.disabled = !portSerie;
  inputEnvoi.disabled = !portSerie;
}

async function rafraichirProgramme() {
  try {
    const r = await fetch('/firmware.json?t=' + Date.now(), { cache: 'no-store' });
    if (!r.ok) {
      programme = null;
    } else {
      programme = await r.json();
    }
  } catch {
    programme = null;
  }
  elResume.textContent = resumeProgramme(programme);
  majBoutons();
}

btnChoisirLecteur.addEventListener('click', async () => {
  try {
    dossierLecteur = await window.showDirectoryPicker({ mode: 'readwrite' });
    elStatutFlash.textContent = `Lecteur sélectionné : ${dossierLecteur.name}`;
    majBoutons();
  } catch (err) {
    elStatutFlash.textContent = messageErreur(err);
  }
});

btnTeleverser.addEventListener('click', async () => {
  if (!programme || !dossierLecteur) return;
  btnTeleverser.disabled = true;
  elStatutFlash.textContent = 'Téléversement sur la carte…';
  try {
    const resp = await fetch('/firmware.bin?t=' + Date.now(), { cache: 'no-store' });
    if (!resp.ok) throw new Error('firmware.bin introuvable : lancez nucleo-compiler.');
    const buf = await resp.arrayBuffer();
    if (buf.byteLength !== programme.taille) {
      await rafraichirProgramme();
      elStatutFlash.textContent = 'Un programme plus récent a été compilé : cliquez à nouveau sur Téléverser.';
      return;
    }
    const fichier = await dossierLecteur.getFileHandle('firmware.bin', { create: true });
    const flux = await fichier.createWritable();
    await flux.write(buf);
    await flux.close();
    elStatutFlash.textContent = `Programme copié sur ${dossierLecteur.name}. La carte redémarre automatiquement.`;
  } catch (err) {
    elStatutFlash.textContent = messageErreur(err);
  } finally {
    majBoutons();
  }
});

function ajouterConsole(texte) {
  const lignes = tampon.ajouter(texte.replace(/\r\n/g, '\n'));
  if (lignes.length > 0) {
    elConsole.textContent = tampon.lignes.join('\n');
    elConsole.scrollTop = elConsole.scrollHeight;
  }
}

async function fermerSerie(message) {
  lectureActive = false;
  try {
    if (lecteurSerie) {
      await lecteurSerie.cancel();
      lecteurSerie.releaseLock();
    }
  } catch {
    // ignore
  }
  try {
    if (ecrivainSerie) {
      ecrivainSerie.releaseLock();
    }
  } catch {
    // ignore
  }
  try {
    if (portSerie) {
      await portSerie.close();
    }
  } catch {
    // ignore
  }
  lecteurSerie = null;
  ecrivainSerie = null;
  portSerie = null;
  elStatutSerie.textContent = message || 'Console non connectée.';
  majBoutons();
}

btnConnecterSerie.addEventListener('click', async () => {
  try {
    // VID 0x0483 = STMicroelectronics (ST-LINK/V2-1 VCP)
    const port = await navigator.serial.requestPort({
      filters: [{ usbVendorId: 0x0483 }],
    });
    const baudRate = Number(selDebit.value) || 115200;
    await port.open({ baudRate });
    portSerie = port;
    elStatutSerie.textContent = `Console connectée (${baudRate} bauds).`;
    majBoutons();

    const decodeur = new TextDecoderStream();
    port.readable.pipeTo(decodeur.writable).catch(() => {});
    lecteurSerie = decodeur.readable.getReader();
    ecrivainSerie = port.writable.getWriter();
    lectureActive = true;

    (async () => {
      try {
        while (lectureActive) {
          const { value, done } = await lecteurSerie.read();
          if (done) break;
          if (value) ajouterConsole(value);
        }
      } catch (err) {
        if (lectureActive) {
          await fermerSerie(`Console interrompue : ${messageErreur(err)}`);
        }
      }
    })();
  } catch (err) {
    elStatutSerie.textContent = messageErreur(err);
    majBoutons();
  }
});

btnDeconnecterSerie.addEventListener('click', () => {
  fermerSerie('Console déconnectée.');
});

btnEffacer.addEventListener('click', () => {
  tampon.vider();
  elConsole.textContent = '';
});

formEnvoi.addEventListener('submit', async (ev) => {
  ev.preventDefault();
  if (!ecrivainSerie) return;
  const texte = inputEnvoi.value;
  if (!texte) return;
  try {
    await ecrivainSerie.write(new TextEncoder().encode(texte + '\n'));
    inputEnvoi.value = '';
  } catch (err) {
    elStatutSerie.textContent = messageErreur(err);
  }
});

if (navigator.serial) {
  navigator.serial.addEventListener('disconnect', (ev) => {
    if (portSerie && ev.target === portSerie) {
      fermerSerie('Carte débranchée.');
    }
  });
}

rafraichirProgramme();
setInterval(rafraichirProgramme, 3000);
