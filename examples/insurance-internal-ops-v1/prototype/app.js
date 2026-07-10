const caseSearch = document.querySelector('#case-search');
const caseItems = [...document.querySelectorAll('.case-item')];
const filterButtons = [...document.querySelectorAll('.segmented button')];
const queueEmpty = document.querySelector('#queue-empty');
const caseList = document.querySelector('#case-list');
const liveRegion = document.querySelector('#live-region');
const toast = document.querySelector('#toast');
let activeFilter = 'all';
let toastTimer;

const caseData = {
  'SYN-CLM-00042': { title: 'Escape of water', subtitle: 'Kitchen flooring · Reported 16 June 2026', status: 'Needs information', statusClass: 'status-warning', type: 'Home claim' },
  'SYN-CLM-00051': { title: 'Storm damage', subtitle: 'Garden wall · Reported 15 June 2026', status: 'Ready for assessment', statusClass: 'status-success', type: 'Home claim' },
  'SYN-CLM-00038': { title: 'Vehicle impact', subtitle: 'Front elevation · Reported 14 June 2026', status: 'Conflicting evidence', statusClass: 'status-danger', type: 'Home claim' },
  'SYN-CLM-00029': { title: 'Theft', subtitle: 'Personal belongings · Reported 13 June 2026', status: 'Documents processing', statusClass: 'status-info', type: 'Contents claim' }
};

function showToast(message) {
  clearTimeout(toastTimer);
  toast.querySelector('span').textContent = message;
  toast.hidden = false;
  liveRegion.textContent = message;
  toastTimer = setTimeout(() => { toast.hidden = true; }, 4200);
}

function updateQueue() {
  const query = caseSearch.value.trim().toLowerCase();
  let visible = 0;
  caseItems.forEach((item) => {
    const matchesFilter = activeFilter === 'all' || item.dataset.state === activeFilter;
    const matchesQuery = !query || item.textContent.toLowerCase().includes(query);
    item.hidden = !(matchesFilter && matchesQuery);
    if (!item.hidden) visible += 1;
  });
  queueEmpty.hidden = visible !== 0;
  caseList.hidden = visible === 0;
}

caseSearch.addEventListener('input', updateQueue);
filterButtons.forEach((button) => {
  button.addEventListener('click', () => {
    filterButtons.forEach((item) => item.classList.toggle('is-active', item === button));
    activeFilter = button.dataset.filter;
    updateQueue();
  });
});

document.querySelector('#clear-filters').addEventListener('click', () => {
  caseSearch.value = '';
  activeFilter = 'all';
  filterButtons.forEach((item) => item.classList.toggle('is-active', item.dataset.filter === 'all'));
  updateQueue();
  caseSearch.focus();
});

caseItems.forEach((item) => {
  item.addEventListener('click', () => {
    if (item.dataset.case !== 'SYN-CLM-00042') {
      showToast(`${item.dataset.case} is shown for queue context only. Open SYN-CLM-00042 for the complete interactive prototype.`);
      return;
    }
    caseItems.forEach((caseItem) => {
      caseItem.classList.toggle('is-selected', caseItem === item);
      caseItem.removeAttribute('aria-current');
    });
    item.setAttribute('aria-current', 'true');
    const data = caseData[item.dataset.case];
    document.querySelector('.breadcrumb span[aria-current="page"]').textContent = item.dataset.case;
    document.querySelector('#case-heading').textContent = data.title;
    document.querySelector('#case-heading + p').textContent = data.subtitle;
    const kickerStatus = document.querySelector('.case-kicker .status');
    kickerStatus.textContent = data.status;
    kickerStatus.className = `status ${data.statusClass}`;
    document.querySelector('.case-kicker > span:last-child').textContent = data.type;
    showToast(`${item.dataset.case} selected.`);
  });
});

const tabs = [...document.querySelectorAll('[role="tab"]')];
const panels = [...document.querySelectorAll('[role="tabpanel"]')];

function activateTab(tab) {
  tabs.forEach((item) => {
    const selected = item === tab;
    item.setAttribute('aria-selected', String(selected));
    item.tabIndex = selected ? 0 : -1;
  });
  panels.forEach((panel) => { panel.hidden = panel.id !== tab.getAttribute('aria-controls'); });
}

tabs.forEach((tab, index) => {
  tab.addEventListener('click', () => activateTab(tab));
  tab.addEventListener('keydown', (event) => {
    if (!['ArrowLeft', 'ArrowRight', 'Home', 'End'].includes(event.key)) return;
    event.preventDefault();
    let nextIndex = index;
    if (event.key === 'ArrowRight') nextIndex = (index + 1) % tabs.length;
    if (event.key === 'ArrowLeft') nextIndex = (index - 1 + tabs.length) % tabs.length;
    if (event.key === 'Home') nextIndex = 0;
    if (event.key === 'End') nextIndex = tabs.length - 1;
    activateTab(tabs[nextIndex]);
    tabs[nextIndex].focus();
  });
});

const sourceDialog = document.querySelector('#source-dialog');
const sourceTitle = document.querySelector('#source-title');
const sourceContent = document.querySelector('#source-content');
const sources = {
  claim: {
    title: 'Claim form · page 1',
    html: `<article class="paper-preview"><div class="paper-brand">Alder Insurance</div><h3>Home claim form</h3><p>Reference: SYN-CLM-00042</p><dl><div><dt>Incident type</dt><dd>Escape of water</dd></div><div><dt>Date reported</dt><dd>16 June 2026</dd></div><div><dt>Incident date</dt><dd><mark>14 June 2026</mark></dd></div><div><dt>Address</dt><dd>12 Example Road</dd></div><div><dt>Affected area</dt><dd>Kitchen flooring</dd></div><div><dt>Repair invoice</dt><dd>Not attached</dd></div></dl><p>The kitchen supply pipe leaked overnight. Flooring is visibly damaged and the water supply has been isolated.</p></article>`
  },
  policy: {
    title: 'Policy context',
    html: `<article class="paper-preview"><div class="paper-brand">Alder Insurance</div><h3>Policy context</h3><p>Reference: SYN-POL-8842</p><dl><div><dt>Policy status</dt><dd>Active</dd></div><div><dt>Insured address</dt><dd>12 Example Road</dd></div><div><dt>Context date</dt><dd><mark>15 June 2026</mark></dd></div><div><dt>Product</dt><dd>Home</dd></div></dl><p>This prototype does not interpret coverage. Policy information is shown only as context for a human reviewer.</p></article>`
  },
  photo: {
    title: 'Kitchen photograph',
    html: `<article class="paper-preview"><div class="paper-brand">Synthetic evidence</div><h3>Photo note</h3><p>A synthetic image record describes visible water damage to kitchen flooring near the sink unit.</p><dl><div><dt>Received</dt><dd>16 June 2026</dd></div><div><dt>Status</dt><dd>Usable</dd></div><div><dt>Location metadata</dt><dd>Not available</dd></div><div><dt>Reviewer note</dt><dd>Source image intentionally omitted</dd></div></dl></article>`
  },
  email: {
    title: 'Supporting email',
    html: `<article class="paper-preview"><div class="paper-brand">Processing result</div><h3>Preview unavailable</h3><p>The supporting email was preserved but cannot be decoded. Its contents are not included in completeness decisions.</p><dl><div><dt>Status</dt><dd>Unreadable</dd></div><div><dt>Manual fallback</dt><dd>Download and inspect in approved mail client</dd></div></dl></article>`
  },
  checklist: {
    title: 'Home checklist v1.4',
    html: `<article class="paper-preview"><div class="paper-brand">Operational checklist</div><h3>Water damage evidence</h3><p>Prototype configuration — requires claims operations validation.</p><dl><div><dt>Claim form</dt><dd>Required</dd></div><div><dt>Policy reference</dt><dd>Required</dd></div><div><dt>Damage evidence</dt><dd>Required</dd></div><div><dt>Repair invoice</dt><dd><mark>Expected for this test</mark></dd></div></dl><p>This checklist is not regulatory guidance and does not determine coverage or liability.</p></article>`
  }
};

document.querySelectorAll('.source-button').forEach((button) => {
  button.addEventListener('click', () => {
    const source = sources[button.dataset.source];
    sourceTitle.textContent = source.title;
    sourceContent.innerHTML = source.html;
    sourceDialog.showModal();
  });
});

const resolveDialog = document.querySelector('#resolve-dialog');
const resolveForm = document.querySelector('#resolve-form');
const resolveTitle = document.querySelector('#resolve-title');
let activeFinding;
const findingNames = { invoice: 'Repair invoice not supplied', date: 'Incident dates do not match', email: 'Supporting email could not be processed' };

document.querySelectorAll('.resolve-button').forEach((button) => {
  button.addEventListener('click', () => {
    activeFinding = button.dataset.finding;
    resolveTitle.textContent = findingNames[activeFinding];
    resolveForm.reset();
    resolveDialog.showModal();
  });
});

resolveForm.addEventListener('submit', (event) => {
  event.preventDefault();
  const disposition = new FormData(resolveForm).get('disposition');
  if (!disposition) {
    showToast('Choose a reviewer disposition before saving.');
    return;
  }
  const finding = document.querySelector(`.finding[data-finding="${activeFinding}"]`);
  finding.dataset.reviewed = 'true';
  finding.querySelector('.finding-number').innerHTML = '<svg class="icon"><use href="#i-check"></use></svg>';
  finding.querySelector('.resolve-button').textContent = 'Update decision';
  resolveDialog.close();
  showToast(`${findingNames[activeFinding]} marked as ${disposition}.`);
});

const confirmDialog = document.querySelector('#confirm-dialog');
const confirmCheck = document.querySelector('#confirm-check');
const sendRequest = document.querySelector('#send-request');

function openConfirmDialog() {
  confirmCheck.checked = false;
  sendRequest.disabled = true;
  confirmDialog.showModal();
}

document.querySelector('#confirm-action').addEventListener('click', openConfirmDialog);
document.querySelector('#edit-action').addEventListener('click', openConfirmDialog);
confirmCheck.addEventListener('change', () => { sendRequest.disabled = !confirmCheck.checked; });
document.querySelector('#confirm-form').addEventListener('submit', (event) => {
  event.preventDefault();
  if (!confirmCheck.checked) return;
  confirmDialog.close();
  const advisory = document.querySelector('.advisory-label');
  advisory.textContent = 'Confirmed · request queued';
  advisory.className = 'advisory-label status-success';
  const confirmButton = document.querySelector('#confirm-action');
  confirmButton.textContent = 'Request confirmed';
  confirmButton.disabled = true;
  showToast('Request confirmed. Case moved to Awaiting information.');
});

document.addEventListener('keydown', (event) => {
  if ((event.metaKey || event.ctrlKey) && event.key.toLowerCase() === 'k') {
    event.preventDefault();
    document.querySelector('#global-search').focus();
  }
});
