const themes = {
  animals: {
    pairName: 'animal friends',
    cards: [
      { name: 'Fox', emoji: '🦊' }, { name: 'Cat', emoji: '🐱' },
      { name: 'Panda', emoji: '🐼' }, { name: 'Frog', emoji: '🐸' },
      { name: 'Bunny', emoji: '🐰' }, { name: 'Bear', emoji: '🐻' },
      { name: 'Koala', emoji: '🐨' }, { name: 'Chick', emoji: '🐥' },
    ],
  },
  dinosaurs: {
    pairName: 'dinosaur buddies',
    cards: [
      { name: 'T-Rex', emoji: '🦖' }, { name: 'Brontosaurus', emoji: '🦕' },
      { name: 'Dino egg', emoji: '🥚' }, { name: 'Volcano', emoji: '🌋' },
      { name: 'Fossil', emoji: '🦴' }, { name: 'Fern', emoji: '🌿' },
      { name: 'Footprint', emoji: '🐾' }, { name: 'Meteor', emoji: '☄️' },
    ],
  },
  space: {
    pairName: 'space pals',
    cards: [
      { name: 'Rocket', emoji: '🚀' }, { name: 'Moon', emoji: '🌙' },
      { name: 'Planet', emoji: '🪐' }, { name: 'Alien', emoji: '👽' },
      { name: 'Star', emoji: '⭐' }, { name: 'Astronaut', emoji: '🧑‍🚀' },
      { name: 'Satellite', emoji: '🛰️' }, { name: 'Comet', emoji: '☄️' },
    ],
  },
  food: {
    pairName: 'tasty treats',
    cards: [
      { name: 'Strawberry', emoji: '🍓' }, { name: 'Pizza', emoji: '🍕' },
      { name: 'Taco', emoji: '🌮' }, { name: 'Donut', emoji: '🍩' },
      { name: 'Watermelon', emoji: '🍉' }, { name: 'Cookie', emoji: '🍪' },
      { name: 'Sushi', emoji: '🍣' }, { name: 'Ice cream', emoji: '🍦' },
    ],
  },
};

const levels = {
  easy: { delay: 1250, description: 'Take your time — cards stay up a little longer.' },
  medium: { delay: 850, description: 'A little quicker — keep those pairs in mind!' },
  hard: { delay: 500, description: 'Quick eyes! Mismatched cards flip back fast.' },
};

const board = document.querySelector('#board');
const movesDisplay = document.querySelector('#moves');
const timerDisplay = document.querySelector('#timer');
const pairsDisplay = document.querySelector('#pairs-found');
const description = document.querySelector('#level-description');
const boardHint = document.querySelector('#board-hint');
const overlay = document.querySelector('#win-overlay');
const confetti = document.querySelector('#confetti');
const winMessage = document.querySelector('#win-message');

let firstCard = null;
let locked = false;
let moves = 0;
let pairs = 0;
let seconds = 0;
let timerInterval = null;
let started = false;
let level = 'easy';
let theme = 'animals';
let flipTimeout = null;

function shuffle(items) {
  const result = [...items];
  for (let i = result.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [result[i], result[j]] = [result[j], result[i]];
  }
  return result;
}

function formatTime(total) {
  const mins = Math.floor(total / 60).toString().padStart(2, '0');
  const secs = (total % 60).toString().padStart(2, '0');
  return `${mins}:${secs}`;
}

function renderBoard() {
  board.replaceChildren();
  const cards = themes[theme].cards;
  const deck = shuffle([...cards, ...cards]);
  deck.forEach((animal, index) => {
    const card = document.createElement('button');
    card.className = 'card';
    card.type = 'button';
    card.dataset.card = animal.name;
    card.setAttribute('aria-label', `Face-down card ${index + 1}`);
    card.setAttribute('aria-pressed', 'false');
    card.innerHTML = `<span class="card-inner"><span class="card-face card-back" aria-hidden="true"></span><span class="card-face card-front" aria-hidden="true">${animal.emoji}</span></span>`;
    card.addEventListener('click', () => flipCard(card, animal));
    board.append(card);
  });
}

function beginTimer() {
  if (started) return;
  started = true;
  timerInterval = window.setInterval(() => {
    seconds += 1;
    timerDisplay.textContent = formatTime(seconds);
  }, 1000);
}

function flipCard(card, animal) {
  if (locked || card.classList.contains('flipped') || card.classList.contains('matched')) return;
  beginTimer();
  card.classList.add('flipped');
  card.setAttribute('aria-pressed', 'true');
  card.setAttribute('aria-label', animal.name);

  if (!firstCard) {
    firstCard = card;
    return;
  }

  moves += 1;
  movesDisplay.textContent = moves;
  const secondCard = card;
  if (firstCard.dataset.card === secondCard.dataset.card) {
    firstCard.classList.add('matched');
    secondCard.classList.add('matched');
    firstCard.disabled = true;
    secondCard.disabled = true;
    firstCard.setAttribute('aria-label', `${firstCard.dataset.card}, matched`);
    secondCard.setAttribute('aria-label', `${secondCard.dataset.card}, matched`);
    firstCard = null;
    pairs += 1;
    pairsDisplay.textContent = pairs;
    if (pairs === themes[theme].cards.length) finishGame();
    return;
  }

  locked = true;
  const previousCard = firstCard;
  firstCard = null;
  flipTimeout = window.setTimeout(() => {
    [previousCard, secondCard].forEach((item) => {
      item.classList.remove('flipped');
      item.setAttribute('aria-pressed', 'false');
      item.setAttribute('aria-label', 'Face-down card');
    });
    locked = false;
  }, levels[level].delay);
}

function celebrate() {
  confetti.replaceChildren();
  const colors = ['#87a779', '#e9b767', '#e48b75', '#a9b9d2', '#d8a4bd', '#f0d989'];
  for (let i = 0; i < 100; i++) {
    const piece = document.createElement('span');
    piece.className = `confetti-piece${i % 3 === 0 ? ' circle' : ''}`;
    piece.style.left = `${Math.random() * 100}%`;
    piece.style.backgroundColor = colors[i % colors.length];
    piece.style.setProperty('--fall', `${2.6 + Math.random() * 2.2}s`);
    piece.style.setProperty('--delay', `${Math.random() * 0.9}s`);
    piece.style.setProperty('--drift', `${(Math.random() - 0.5) * 170}px`);
    piece.style.setProperty('--rotation', `${Math.random() * 180}deg`);
    piece.style.setProperty('--spin', `${Math.random() * 900 - 450}deg`);
    confetti.append(piece);
  }
}

function finishGame() {
  window.clearInterval(timerInterval);
  winMessage.textContent = `All 8 pairs of ${themes[theme].pairName} are together. You did it in ${moves} moves and ${formatTime(seconds)}!`;
  celebrate();
  window.setTimeout(() => {
    overlay.classList.add('show');
    overlay.setAttribute('aria-hidden', 'false');
    document.querySelector('#play-again').focus();
  }, 450);
}

function newGame() {
  window.clearInterval(timerInterval);
  window.clearTimeout(flipTimeout);
  firstCard = null;
  locked = false;
  moves = 0;
  pairs = 0;
  seconds = 0;
  started = false;
  movesDisplay.textContent = '0';
  pairsDisplay.textContent = '0';
  timerDisplay.textContent = '00:00';
  overlay.classList.remove('show');
  overlay.setAttribute('aria-hidden', 'true');
  confetti.replaceChildren();
  boardHint.innerHTML = `<span class="footer-dot"></span> Your ${themes[theme].pairName} are hiding!`;
  renderBoard();
}

document.querySelectorAll('.theme-button').forEach((button) => {
  button.addEventListener('click', () => {
    theme = button.dataset.theme;
    document.querySelectorAll('.theme-button').forEach((item) => {
      const active = item === button;
      item.classList.toggle('active', active);
      item.setAttribute('aria-pressed', String(active));
    });
    newGame();
  });
});

document.querySelectorAll('.level-button').forEach((button) => {
  button.addEventListener('click', () => {
    level = button.dataset.level;
    document.querySelectorAll('.level-button').forEach((item) => {
      const active = item === button;
      item.classList.toggle('active', active);
      item.setAttribute('aria-pressed', String(active));
    });
    description.textContent = levels[level].description;
    newGame();
  });
});

document.querySelector('#restart').addEventListener('click', newGame);
document.querySelector('#play-again').addEventListener('click', newGame);
newGame();
