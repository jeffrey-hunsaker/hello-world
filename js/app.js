(function () {
  'use strict';

  var STORAGE_KEY = 'bow_data_v1';

  var STATUS_OPTIONS = ['planned', 'ongoing', 'on-hold', 'completed'];
  var PRIORITY_OPTIONS = ['low', 'medium', 'high'];
  var BACKLOG_STATUS_OPTIONS = ['not-started', 'in-progress', 'done'];
  var PREFIX = { engagement: 'eng', consultant: 'con', stakeholder: 'sh', backlog: 'bl' };

  // Bundled seed data so the app works fully offline (including opened directly
  // via file://, where fetching data/sample-data.json would be blocked by CORS).
  var SAMPLE_DATA = {
    "meta": { "version": 1, "description": "Consulting Book of Work data store" },
    "consultants": [
      { "id": "con-1", "name": "Ava Thompson", "role": "Engagement Lead", "email": "ava.thompson@example.com", "skills": ["Strategy", "Change Management"] },
      { "id": "con-2", "name": "Marcus Lee", "role": "Senior Consultant", "email": "marcus.lee@example.com", "skills": ["Data Analytics", "Process Improvement"] },
      { "id": "con-3", "name": "Priya Nair", "role": "Technical Architect", "email": "priya.nair@example.com", "skills": ["Cloud Architecture", "Integration"] },
      { "id": "con-4", "name": "Diego Fernandez", "role": "Business Analyst", "email": "diego.fernandez@example.com", "skills": ["Requirements", "Financial Modeling"] }
    ],
    "stakeholders": [
      { "id": "sh-1", "name": "Linda Park", "organization": "Northwind Retail", "role": "VP Operations", "email": "linda.park@northwind.example" },
      { "id": "sh-2", "name": "Robert Chen", "organization": "Northwind Retail", "role": "CIO", "email": "robert.chen@northwind.example" },
      { "id": "sh-3", "name": "Sofia Ricci", "organization": "Atlas Health Group", "role": "Director of Strategy", "email": "sofia.ricci@atlashealth.example" }
    ],
    "engagements": [
      { "id": "eng-1", "name": "Supply Chain Optimization", "client": "Northwind Retail", "status": "ongoing", "startDate": "2026-05-01", "endDate": "2026-08-15", "budget": 250000, "description": "Redesign distribution network and inventory planning to reduce lead times.", "consultantIds": ["con-1", "con-2"], "stakeholderIds": ["sh-1", "sh-2"] },
      { "id": "eng-2", "name": "Cloud Migration Phase 2", "client": "Atlas Health Group", "status": "planned", "startDate": "2026-08-01", "endDate": "2026-11-30", "budget": 400000, "description": "Migrate remaining on-prem workloads to cloud infrastructure.", "consultantIds": ["con-3"], "stakeholderIds": ["sh-3"] },
      { "id": "eng-3", "name": "Financial Reporting Overhaul", "client": "Northwind Retail", "status": "completed", "startDate": "2026-01-10", "endDate": "2026-04-20", "budget": 180000, "description": "Rebuild monthly financial close and reporting process.", "consultantIds": ["con-4"], "stakeholderIds": ["sh-2"] },
      { "id": "eng-4", "name": "Patient Intake Process Redesign", "client": "Atlas Health Group", "status": "on-hold", "startDate": "2026-06-15", "endDate": "2026-09-01", "budget": 120000, "description": "Streamline patient intake workflow and reduce wait times.", "consultantIds": ["con-1"], "stakeholderIds": ["sh-3"] },
      { "id": "eng-5", "name": "Data Governance Framework", "client": "Northwind Retail", "status": "planned", "startDate": "2026-09-15", "endDate": "2027-01-31", "budget": 300000, "description": "Establish enterprise data governance policies and stewardship model.", "consultantIds": ["con-2", "con-3"], "stakeholderIds": ["sh-1"] }
    ],
    "backlog": [
      { "id": "bl-1", "title": "Warehouse WMS integration", "description": "Integrate new warehouse management system with ERP.", "priority": "high", "status": "in-progress", "engagementId": "eng-1", "createdDate": "2026-05-05" },
      { "id": "bl-2", "title": "Vendor scorecard dashboard", "description": "Build supplier performance scorecard for procurement team.", "priority": "medium", "status": "not-started", "engagementId": "eng-1", "createdDate": "2026-05-12" },
      { "id": "bl-3", "title": "Cloud cost governance model", "description": "Define tagging and chargeback model prior to migration.", "priority": "high", "status": "not-started", "engagementId": "eng-2", "createdDate": "2026-06-01" },
      { "id": "bl-4", "title": "Executive steering deck template", "description": "Standard template for monthly steering committee updates.", "priority": "low", "status": "done", "engagementId": null, "createdDate": "2026-03-01" },
      { "id": "bl-5", "title": "Data catalog tool evaluation", "description": "Evaluate and shortlist data catalog tooling options.", "priority": "medium", "status": "not-started", "engagementId": "eng-5", "createdDate": "2026-06-20" },
      { "id": "bl-6", "title": "New consultant onboarding guide", "description": "Internal playbook for onboarding new consultants onto engagements.", "priority": "low", "status": "in-progress", "engagementId": null, "createdDate": "2026-02-15" }
    ]
  };

  var SCHEMAS = {
    engagement: {
      plural: 'engagements',
      label: 'Engagement',
      fields: [
        { key: 'name', label: 'Name', type: 'text', required: true },
        { key: 'client', label: 'Client', type: 'text', required: true },
        { key: 'status', label: 'Status', type: 'select', options: STATUS_OPTIONS, default: 'planned' },
        { key: 'startDate', label: 'Start Date', type: 'date', required: true },
        { key: 'endDate', label: 'End Date', type: 'date', required: true },
        { key: 'budget', label: 'Budget ($)', type: 'number' },
        { key: 'description', label: 'Description', type: 'textarea' },
        { key: 'consultantIds', label: 'Consultants', type: 'multiselect', ref: 'consultants' },
        { key: 'stakeholderIds', label: 'Stakeholders', type: 'multiselect', ref: 'stakeholders' }
      ]
    },
    consultant: {
      plural: 'consultants',
      label: 'Consultant',
      fields: [
        { key: 'name', label: 'Name', type: 'text', required: true },
        { key: 'role', label: 'Role', type: 'text' },
        { key: 'email', label: 'Email', type: 'email' },
        { key: 'skills', label: 'Skills (comma separated)', type: 'taglist' }
      ]
    },
    stakeholder: {
      plural: 'stakeholders',
      label: 'Stakeholder',
      fields: [
        { key: 'name', label: 'Name', type: 'text', required: true },
        { key: 'organization', label: 'Organization', type: 'text' },
        { key: 'role', label: 'Role', type: 'text' },
        { key: 'email', label: 'Email', type: 'email' }
      ]
    },
    backlog: {
      plural: 'backlog',
      label: 'Backlog Item',
      fields: [
        { key: 'title', label: 'Title', type: 'text', required: true },
        { key: 'priority', label: 'Priority', type: 'select', options: PRIORITY_OPTIONS, default: 'medium' },
        { key: 'status', label: 'Status', type: 'select', options: BACKLOG_STATUS_OPTIONS, default: 'not-started' },
        { key: 'engagementId', label: 'Engagement', type: 'select-nullable', ref: 'engagements' },
        { key: 'description', label: 'Description', type: 'textarea' }
      ]
    }
  };

  // ---------- State ----------
  var data = null;
  var fileHandle = null;
  var dirty = false;
  var ganttStatusFilter = new Set(STATUS_OPTIONS);
  var formContext = null; // { entityType, id }

  // ---------- Utilities ----------
  function uid(prefix) {
    return prefix + '-' + Date.now().toString(36) + '-' + Math.random().toString(36).slice(2, 8);
  }

  function escapeHtml(str) {
    if (str === undefined || str === null) return '';
    return String(str).replace(/[&<>"']/g, function (c) {
      return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
    });
  }

  function parseDate(str) {
    var parts = str.split('-').map(Number);
    return new Date(parts[0], parts[1] - 1, parts[2]);
  }

  function fmtDate(str) {
    if (!str) return '—';
    var d = parseDate(str);
    return d.toLocaleDateString('default', { year: 'numeric', month: 'short', day: 'numeric' });
  }

  function fmtMoney(n) {
    if (n === undefined || n === null || n === '') return '—';
    return '$' + Number(n).toLocaleString();
  }

  function daysBetween(a, b) {
    return Math.round((b - a) / 86400000);
  }
  function startOfMonth(d) { return new Date(d.getFullYear(), d.getMonth(), 1); }
  function endOfMonth(d) { return new Date(d.getFullYear(), d.getMonth() + 1, 0); }
  function addMonths(d, n) { return new Date(d.getFullYear(), d.getMonth() + n, 1); }

  var toastTimer = null;
  function toast(msg) {
    var el = document.getElementById('toast');
    el.textContent = msg;
    el.classList.remove('hidden');
    clearTimeout(toastTimer);
    toastTimer = setTimeout(function () { el.classList.add('hidden'); }, 2600);
  }

  function findById(plural, id) {
    return (data[plural] || []).find(function (x) { return x.id === id; });
  }

  function namesFromIds(plural, ids) {
    return (ids || []).map(function (id) {
      var r = findById(plural, id);
      return r ? r.name : null;
    }).filter(Boolean);
  }

  function chipList(names) {
    if (!names.length) return '<div class="empty-state">None</div>';
    return '<div class="chip-list">' + names.map(function (n) {
      return '<span class="chip">' + escapeHtml(n) + '</span>';
    }).join('') + '</div>';
  }

  function emptyRow(colspan, text) {
    return '<tr><td colspan="' + colspan + '" class="empty-state">' + (text || 'No records yet.') + '</td></tr>';
  }

  function ensureShape(d) {
    d.engagements = d.engagements || [];
    d.consultants = d.consultants || [];
    d.stakeholders = d.stakeholders || [];
    d.backlog = d.backlog || [];
    d.engagements.forEach(function (e) {
      e.consultantIds = e.consultantIds || [];
      e.stakeholderIds = e.stakeholderIds || [];
    });
  }

  function markDirty() { dirty = true; }

  function persistLocal() {
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(data));
    } catch (e) {
      console.error('Could not save to localStorage', e);
    }
  }

  // ---------- Init ----------
  function init() {
    var cached = null;
    try { cached = localStorage.getItem(STORAGE_KEY); } catch (e) { /* ignore */ }
    if (cached) {
      try {
        data = JSON.parse(cached);
        ensureShape(data);
      } catch (e) {
        data = null;
      }
    }
    if (!data) {
      data = JSON.parse(JSON.stringify(SAMPLE_DATA));
      ensureShape(data);
      persistLocal();
    }
    renderAll();
    wireEvents();
  }

  // ---------- Rendering ----------
  function renderAll() {
    renderStats();
    renderGanttFilters();
    renderGantt();
    renderEngagementsTable();
    renderBacklogTable();
    renderConsultantsTable();
    renderStakeholdersTable();
    updateFileStatus();
  }

  function renderStats() {
    var el = document.getElementById('statsRow');
    var ongoing = data.engagements.filter(function (e) { return e.status === 'ongoing'; }).length;
    var planned = data.engagements.filter(function (e) { return e.status === 'planned'; }).length;
    var openBacklog = data.backlog.filter(function (b) { return b.status !== 'done'; }).length;
    var stats = [
      { label: 'Total Engagements', value: data.engagements.length },
      { label: 'Ongoing', value: ongoing },
      { label: 'Planned', value: planned },
      { label: 'Open Backlog Items', value: openBacklog },
      { label: 'Consultants', value: data.consultants.length },
      { label: 'Stakeholders', value: data.stakeholders.length }
    ];
    el.innerHTML = stats.map(function (s) {
      return '<div class="stat-card"><div class="stat-value">' + s.value + '</div><div class="stat-label">' + s.label + '</div></div>';
    }).join('');
  }

  function renderGanttFilters() {
    var el = document.getElementById('ganttFilters');
    el.innerHTML = STATUS_OPTIONS.map(function (s) {
      return '<label><input type="checkbox" data-gantt-filter="' + s + '" ' + (ganttStatusFilter.has(s) ? 'checked' : '') + '> ' + s + '</label>';
    }).join('');
  }

  function renderGantt() {
    var container = document.getElementById('ganttChart');
    var filtered = data.engagements.filter(function (e) { return ganttStatusFilter.has(e.status); });
    if (!filtered.length) {
      container.innerHTML = '<div class="gantt-empty">No engagements match the current filters.</div>';
      return;
    }
    var starts = filtered.map(function (e) { return parseDate(e.startDate); });
    var ends = filtered.map(function (e) { return parseDate(e.endDate); });
    var minDate = startOfMonth(new Date(Math.min.apply(null, starts)));
    var maxDate = endOfMonth(new Date(Math.max.apply(null, ends)));
    var totalDays = Math.max(daysBetween(minDate, maxDate) + 1, 1);

    var months = [];
    var cursor = new Date(minDate);
    while (cursor <= maxDate) {
      months.push(new Date(cursor));
      cursor = addMonths(cursor, 1);
    }

    var monthLabelsHtml = months.map(function (m) {
      var left = (daysBetween(minDate, m) / totalDays) * 100;
      return '<div class="gantt-month-label" style="left:' + left + '%;">' + m.toLocaleDateString('default', { month: 'short', year: 'numeric' }) + '</div>';
    }).join('');

    var sorted = filtered.slice().sort(function (a, b) { return a.startDate.localeCompare(b.startDate); });
    var rowsHtml = sorted.map(function (e) {
      var s = parseDate(e.startDate), en = parseDate(e.endDate);
      var left = (daysBetween(minDate, s) / totalDays) * 100;
      var width = Math.max(((daysBetween(s, en) + 1) / totalDays) * 100, 0.8);
      return '' +
        '<div class="gantt-row">' +
        '  <div class="gantt-row-label">' + escapeHtml(e.name) + '<small>' + escapeHtml(e.client) + '</small></div>' +
        '  <div class="gantt-track">' +
        '    <div class="gantt-bar ' + e.status + '" style="left:' + left + '%; width:' + width + '%;" data-detail="engagement" data-id="' + e.id + '" title="' + escapeHtml(e.name) + ': ' + fmtDate(e.startDate) + ' – ' + fmtDate(e.endDate) + '">' + escapeHtml(e.name) + '</div>' +
        '  </div>' +
        '</div>';
    }).join('');

    var today = new Date();
    var todayHtml = '';
    if (today >= minDate && today <= maxDate) {
      var todayLeft = (daysBetween(minDate, today) / totalDays) * 100;
      todayHtml = '<div class="gantt-today-line" style="left:' + todayLeft + '%;" title="Today"></div>';
    }

    container.innerHTML =
      '<div class="gantt-months">' +
      '  <div></div>' +
      '  <div style="position:relative; height:24px;">' + monthLabelsHtml + '</div>' +
      '</div>' +
      '<div style="position:relative;">' +
      rowsHtml +
      '  <div style="position:absolute; top:0; left:220px; right:0; bottom:0; pointer-events:none;">' + todayHtml + '</div>' +
      '</div>';
  }

  function renderEngagementsTable() {
    var tbody = document.querySelector('#table-engagements tbody');
    var rows = data.engagements.slice().sort(function (a, b) { return a.startDate.localeCompare(b.startDate); });
    tbody.innerHTML = rows.length ? rows.map(function (e) {
      return '' +
        '<tr>' +
        '  <td><button class="link-btn" data-detail="engagement" data-id="' + e.id + '">' + escapeHtml(e.name) + '</button></td>' +
        '  <td>' + escapeHtml(e.client) + '</td>' +
        '  <td><span class="badge ' + e.status + '">' + escapeHtml(e.status) + '</span></td>' +
        '  <td>' + fmtDate(e.startDate) + '</td>' +
        '  <td>' + fmtDate(e.endDate) + '</td>' +
        '  <td>' + (namesFromIds('consultants', e.consultantIds).join(', ') || '—') + '</td>' +
        '  <td class="row-actions">' +
        '    <button class="link-btn" data-edit="engagement" data-id="' + e.id + '">Edit</button>' +
        '    <button class="btn-danger" data-delete="engagement" data-id="' + e.id + '">Delete</button>' +
        '  </td>' +
        '</tr>';
    }).join('') : emptyRow(7);
  }

  function renderBacklogTable() {
    var tbody = document.querySelector('#table-backlog tbody');
    var rows = data.backlog.slice().sort(function (a, b) { return (a.createdDate || '').localeCompare(b.createdDate || ''); });
    tbody.innerHTML = rows.length ? rows.map(function (b) {
      var eng = b.engagementId ? findById('engagements', b.engagementId) : null;
      return '' +
        '<tr>' +
        '  <td><button class="link-btn" data-edit="backlog" data-id="' + b.id + '">' + escapeHtml(b.title) + '</button></td>' +
        '  <td><span class="badge priority-' + b.priority + '">' + escapeHtml(b.priority) + '</span></td>' +
        '  <td>' + escapeHtml(b.status) + '</td>' +
        '  <td>' + (eng ? '<button class="link-btn" data-detail="engagement" data-id="' + eng.id + '">' + escapeHtml(eng.name) + '</button>' : '<span class="empty-state">Unassigned</span>') + '</td>' +
        '  <td>' + fmtDate(b.createdDate) + '</td>' +
        '  <td class="row-actions">' +
        '    <button class="link-btn" data-edit="backlog" data-id="' + b.id + '">Edit</button>' +
        '    <button class="btn-danger" data-delete="backlog" data-id="' + b.id + '">Delete</button>' +
        '  </td>' +
        '</tr>';
    }).join('') : emptyRow(6);
  }

  function renderConsultantsTable() {
    var tbody = document.querySelector('#table-consultants tbody');
    var rows = data.consultants;
    tbody.innerHTML = rows.length ? rows.map(function (c) {
      var engs = data.engagements.filter(function (e) { return (e.consultantIds || []).indexOf(c.id) !== -1; });
      return '' +
        '<tr>' +
        '  <td><button class="link-btn" data-edit="consultant" data-id="' + c.id + '">' + escapeHtml(c.name) + '</button></td>' +
        '  <td>' + escapeHtml(c.role || '—') + '</td>' +
        '  <td>' + escapeHtml(c.email || '—') + '</td>' +
        '  <td>' + ((c.skills || []).join(', ') || '—') + '</td>' +
        '  <td>' + (engs.map(function (e) { return escapeHtml(e.name); }).join(', ') || '—') + '</td>' +
        '  <td class="row-actions">' +
        '    <button class="link-btn" data-edit="consultant" data-id="' + c.id + '">Edit</button>' +
        '    <button class="btn-danger" data-delete="consultant" data-id="' + c.id + '">Delete</button>' +
        '  </td>' +
        '</tr>';
    }).join('') : emptyRow(6);
  }

  function renderStakeholdersTable() {
    var tbody = document.querySelector('#table-stakeholders tbody');
    var rows = data.stakeholders;
    tbody.innerHTML = rows.length ? rows.map(function (s) {
      var engs = data.engagements.filter(function (e) { return (e.stakeholderIds || []).indexOf(s.id) !== -1; });
      return '' +
        '<tr>' +
        '  <td><button class="link-btn" data-edit="stakeholder" data-id="' + s.id + '">' + escapeHtml(s.name) + '</button></td>' +
        '  <td>' + escapeHtml(s.organization || '—') + '</td>' +
        '  <td>' + escapeHtml(s.role || '—') + '</td>' +
        '  <td>' + escapeHtml(s.email || '—') + '</td>' +
        '  <td>' + (engs.map(function (e) { return escapeHtml(e.name); }).join(', ') || '—') + '</td>' +
        '  <td class="row-actions">' +
        '    <button class="link-btn" data-edit="stakeholder" data-id="' + s.id + '">Edit</button>' +
        '    <button class="btn-danger" data-delete="stakeholder" data-id="' + s.id + '">Delete</button>' +
        '  </td>' +
        '</tr>';
    }).join('') : emptyRow(6);
  }

  function updateFileStatus() {
    var el = document.getElementById('fileStatus');
    if (fileHandle) {
      el.textContent = 'Connected: ' + fileHandle.name + (dirty ? ' (unsaved changes)' : '');
    } else {
      el.textContent = 'Browser storage only' + (dirty ? ' (unsaved changes)' : '');
    }
  }

  // ---------- Modal / forms ----------
  function showModal() { document.getElementById('modalOverlay').classList.remove('hidden'); }
  function closeModal() {
    document.getElementById('modalOverlay').classList.add('hidden');
    document.getElementById('modalBody').innerHTML = '';
    formContext = null;
  }

  function fieldHtml(field, record) {
    var val = record[field.key];
    var id = 'f_' + field.key;
    var inner = '';
    switch (field.type) {
      case 'text':
      case 'email':
      case 'number':
      case 'date':
        inner = '<input type="' + field.type + '" id="' + id + '" data-field="' + field.key + '" data-type="' + field.type + '" value="' + escapeHtml(val === undefined || val === null ? '' : val) + '" ' + (field.required ? 'required' : '') + '>';
        break;
      case 'textarea':
        inner = '<textarea id="' + id + '" data-field="' + field.key + '" data-type="textarea">' + escapeHtml(val || '') + '</textarea>';
        break;
      case 'select': {
        var opts = field.options.map(function (o) {
          var selected = (val || field.default) === o;
          return '<option value="' + o + '" ' + (selected ? 'selected' : '') + '>' + o + '</option>';
        }).join('');
        inner = '<select id="' + id + '" data-field="' + field.key + '" data-type="select">' + opts + '</select>';
        break;
      }
      case 'select-nullable': {
        var list = data[field.ref] || [];
        var opts2 = ['<option value="">— None —</option>'].concat(list.map(function (item) {
          return '<option value="' + item.id + '" ' + (val === item.id ? 'selected' : '') + '>' + escapeHtml(item.name || item.title) + '</option>';
        })).join('');
        inner = '<select id="' + id + '" data-field="' + field.key + '" data-type="select-nullable">' + opts2 + '</select>';
        break;
      }
      case 'multiselect': {
        var list2 = data[field.ref] || [];
        var selectedSet = new Set(val || []);
        if (!list2.length) {
          inner = '<div class="empty-state">No records yet.</div><div data-field="' + field.key + '" data-type="multiselect" style="display:none"></div>';
        } else {
          inner = '<div class="checkbox-list" data-field="' + field.key + '" data-type="multiselect">' +
            list2.map(function (item) {
              return '<label><input type="checkbox" value="' + item.id + '" ' + (selectedSet.has(item.id) ? 'checked' : '') + '> ' + escapeHtml(item.name) + '</label>';
            }).join('') + '</div>';
        }
        break;
      }
      case 'taglist':
        inner = '<input type="text" id="' + id + '" data-field="' + field.key + '" data-type="taglist" value="' + escapeHtml((val || []).join(', ')) + '">';
        break;
    }
    return '<div class="form-field"><label for="' + id + '">' + field.label + '</label>' + inner + '</div>';
  }

  function buildFormHtml(entityType, schema, record) {
    var fieldsHtml = schema.fields.map(function (f) { return fieldHtml(f, record); }).join('');
    return '' +
      '<form id="entityForm">' +
      fieldsHtml +
      '<div class="form-actions">' +
      '<div>' + (record.id ? '<button type="button" class="btn-danger" data-delete="' + entityType + '" data-id="' + record.id + '">Delete</button>' : '') + '</div>' +
      '<div class="right">' +
      '<button type="button" class="btn-secondary" id="formCancel">Cancel</button>' +
      '<button type="submit" class="btn-primary">Save</button>' +
      '</div>' +
      '</div>' +
      '</form>';
  }

  function openForm(entityType, id) {
    var schema = SCHEMAS[entityType];
    var record = id ? findById(schema.plural, id) : {};
    formContext = { entityType: entityType, id: id || null };
    document.getElementById('modalTitle').textContent = (id ? 'Edit ' : 'New ') + schema.label;
    document.getElementById('modalBody').innerHTML = buildFormHtml(entityType, schema, record);
    showModal();
  }

  function collectFormData(schema) {
    var record = {};
    schema.fields.forEach(function (field) {
      var el;
      if (field.type === 'multiselect') {
        var container = document.querySelector('#entityForm [data-field="' + field.key + '"]');
        record[field.key] = Array.prototype.slice.call(container.querySelectorAll('input[type=checkbox]:checked')).map(function (cb) { return cb.value; });
      } else if (field.type === 'taglist') {
        el = document.querySelector('#entityForm [data-field="' + field.key + '"]');
        record[field.key] = el.value.split(',').map(function (s) { return s.trim(); }).filter(Boolean);
      } else if (field.type === 'number') {
        el = document.querySelector('#entityForm [data-field="' + field.key + '"]');
        record[field.key] = el.value === '' ? null : Number(el.value);
      } else if (field.type === 'select-nullable') {
        el = document.querySelector('#entityForm [data-field="' + field.key + '"]');
        record[field.key] = el.value || null;
      } else {
        el = document.querySelector('#entityForm [data-field="' + field.key + '"]');
        record[field.key] = el.value;
      }
    });
    return record;
  }

  function openEngagementDetail(id) {
    var e = findById('engagements', id);
    if (!e) return;
    formContext = null;
    document.getElementById('modalTitle').textContent = e.name;
    var consultants = (e.consultantIds || []).map(function (cid) { return findById('consultants', cid); }).filter(Boolean);
    var stakeholders = (e.stakeholderIds || []).map(function (sid) { return findById('stakeholders', sid); }).filter(Boolean);
    var backlogItems = data.backlog.filter(function (b) { return b.engagementId === e.id; });
    document.getElementById('modalBody').innerHTML = '' +
      '<div class="detail-grid">' +
      '  <div class="detail-item"><div class="k">Client</div><div class="v">' + escapeHtml(e.client) + '</div></div>' +
      '  <div class="detail-item"><div class="k">Status</div><div class="v"><span class="badge ' + e.status + '">' + escapeHtml(e.status) + '</span></div></div>' +
      '  <div class="detail-item"><div class="k">Start Date</div><div class="v">' + fmtDate(e.startDate) + '</div></div>' +
      '  <div class="detail-item"><div class="k">End Date</div><div class="v">' + fmtDate(e.endDate) + '</div></div>' +
      '  <div class="detail-item"><div class="k">Budget</div><div class="v">' + fmtMoney(e.budget) + '</div></div>' +
      '</div>' +
      (e.description ? '<div class="detail-section"><h4>Description</h4><div>' + escapeHtml(e.description) + '</div></div>' : '') +
      '<div class="detail-section"><h4>Consultants</h4>' + chipList(consultants.map(function (c) { return c.name; })) + '</div>' +
      '<div class="detail-section"><h4>Stakeholders</h4>' + chipList(stakeholders.map(function (s) { return s.name; })) + '</div>' +
      '<div class="detail-section"><h4>Backlog Items (' + backlogItems.length + ')</h4>' +
      (backlogItems.length ? backlogItems.map(function (b) {
        return '<div class="detail-list-item"><button class="link-btn" data-edit="backlog" data-id="' + b.id + '">' + escapeHtml(b.title) + '</button> — <span class="badge priority-' + b.priority + '">' + escapeHtml(b.priority) + '</span> · ' + escapeHtml(b.status) + '</div>';
      }).join('') : '<div class="empty-state">No backlog items linked.</div>') +
      '</div>' +
      '<div class="form-actions">' +
      '<button class="btn-danger" data-delete="engagement" data-id="' + e.id + '">Delete</button>' +
      '<div class="right">' +
      '<button type="button" class="btn-secondary" id="detailClose">Close</button>' +
      '<button class="btn-primary" data-edit="engagement" data-id="' + e.id + '">Edit</button>' +
      '</div>' +
      '</div>';
    showModal();
  }

  function openDetail(entityType, id) {
    if (entityType === 'engagement') openEngagementDetail(id);
  }

  function deleteRecord(entityType, id) {
    var schema = SCHEMAS[entityType];
    if (!confirm('Delete this ' + schema.label.toLowerCase() + '? This cannot be undone.')) return;
    data[schema.plural] = data[schema.plural].filter(function (x) { return x.id !== id; });
    if (entityType === 'consultant') {
      data.engagements.forEach(function (e) { e.consultantIds = (e.consultantIds || []).filter(function (cid) { return cid !== id; }); });
    }
    if (entityType === 'stakeholder') {
      data.engagements.forEach(function (e) { e.stakeholderIds = (e.stakeholderIds || []).filter(function (sid) { return sid !== id; }); });
    }
    if (entityType === 'engagement') {
      data.backlog.forEach(function (b) { if (b.engagementId === id) b.engagementId = null; });
    }
    markDirty();
    persistLocal();
    closeModal();
    renderAll();
    toast(schema.label + ' deleted');
  }

  // ---------- File I/O ----------
  async function openFileFromDisk() {
    if (!('showOpenFilePicker' in window)) {
      toast('This browser does not support direct file access. Use Import instead.');
      return;
    }
    try {
      var handles = await window.showOpenFilePicker({
        types: [{ description: 'JSON', accept: { 'application/json': ['.json'] } }]
      });
      var handle = handles[0];
      var file = await handle.getFile();
      var text = await file.text();
      var parsed = JSON.parse(text);
      ensureShape(parsed);
      data = parsed;
      fileHandle = handle;
      dirty = false;
      persistLocal();
      renderAll();
      toast('Loaded ' + file.name);
    } catch (err) {
      if (err.name !== 'AbortError') {
        console.error(err);
        toast('Could not open file: ' + err.message);
      }
    }
  }

  async function saveToDisk() {
    if (!('showSaveFilePicker' in window) && !fileHandle) {
      exportJson();
      return;
    }
    try {
      if (!fileHandle) {
        fileHandle = await window.showSaveFilePicker({
          suggestedName: 'book-of-work-data.json',
          types: [{ description: 'JSON', accept: { 'application/json': ['.json'] } }]
        });
      }
      var writable = await fileHandle.createWritable();
      await writable.write(JSON.stringify(data, null, 2));
      await writable.close();
      dirty = false;
      updateFileStatus();
      toast('Saved to ' + fileHandle.name);
    } catch (err) {
      if (err.name !== 'AbortError') {
        console.error(err);
        toast('Could not save file: ' + err.message);
      }
    }
  }

  function exportJson() {
    var blob = new Blob([JSON.stringify(data, null, 2)], { type: 'application/json' });
    var url = URL.createObjectURL(blob);
    var a = document.createElement('a');
    a.href = url;
    a.download = 'book-of-work-data.json';
    document.body.appendChild(a);
    a.click();
    document.body.removeChild(a);
    URL.revokeObjectURL(url);
    toast('Downloaded book-of-work-data.json');
  }

  function importJson(ev) {
    var file = ev.target.files[0];
    if (!file) return;
    var reader = new FileReader();
    reader.onload = function () {
      try {
        var parsed = JSON.parse(reader.result);
        ensureShape(parsed);
        data = parsed;
        fileHandle = null;
        dirty = false;
        persistLocal();
        renderAll();
        toast('Imported ' + file.name);
      } catch (err) {
        toast('Invalid JSON file: ' + err.message);
      }
    };
    reader.readAsText(file);
    ev.target.value = '';
  }

  function loadSampleData() {
    if (!confirm('Replace current data with the bundled sample data? Unsaved changes will be lost.')) return;
    data = JSON.parse(JSON.stringify(SAMPLE_DATA));
    ensureShape(data);
    fileHandle = null;
    dirty = false;
    persistLocal();
    renderAll();
    toast('Sample data loaded');
  }

  // ---------- Navigation ----------
  function switchView(view) {
    document.querySelectorAll('.tab').forEach(function (t) { t.classList.toggle('active', t.dataset.view === view); });
    document.querySelectorAll('.view').forEach(function (v) { v.classList.toggle('active', v.id === 'view-' + view); });
  }

  // ---------- Events ----------
  function wireEvents() {
    document.getElementById('btnAddEngagement').addEventListener('click', function () { openForm('engagement'); });
    document.getElementById('btnAddBacklog').addEventListener('click', function () { openForm('backlog'); });
    document.getElementById('btnAddConsultant').addEventListener('click', function () { openForm('consultant'); });
    document.getElementById('btnAddStakeholder').addEventListener('click', function () { openForm('stakeholder'); });

    document.getElementById('btnOpenFile').addEventListener('click', openFileFromDisk);
    document.getElementById('btnSaveFile').addEventListener('click', saveToDisk);
    document.getElementById('btnExport').addEventListener('click', exportJson);
    document.getElementById('importInput').addEventListener('change', importJson);
    document.getElementById('btnSample').addEventListener('click', loadSampleData);

    document.getElementById('modalClose').addEventListener('click', closeModal);

    document.addEventListener('click', function (ev) {
      var tab = ev.target.closest('.tab');
      if (tab) { switchView(tab.dataset.view); return; }

      var detailBtn = ev.target.closest('[data-detail]');
      if (detailBtn) { openDetail(detailBtn.dataset.detail, detailBtn.dataset.id); return; }

      var editBtn = ev.target.closest('[data-edit]');
      if (editBtn) { openForm(editBtn.dataset.edit, editBtn.dataset.id); return; }

      var deleteBtn = ev.target.closest('[data-delete]');
      if (deleteBtn) { deleteRecord(deleteBtn.dataset.delete, deleteBtn.dataset.id); return; }

      if (ev.target.id === 'formCancel' || ev.target.id === 'detailClose') { closeModal(); return; }
      if (ev.target.id === 'modalOverlay') { closeModal(); return; }
    });

    document.addEventListener('change', function (ev) {
      if (ev.target.matches('[data-gantt-filter]')) {
        var status = ev.target.dataset.ganttFilter;
        if (ev.target.checked) ganttStatusFilter.add(status); else ganttStatusFilter.delete(status);
        renderGantt();
      }
    });

    document.addEventListener('submit', function (ev) {
      if (ev.target.id !== 'entityForm' || !formContext) return;
      ev.preventDefault();
      var schema = SCHEMAS[formContext.entityType];
      var values = collectFormData(schema);
      if (formContext.entityType === 'engagement' && values.startDate && values.endDate && values.endDate < values.startDate) {
        toast('End date cannot be before start date');
        return;
      }
      if (formContext.id) {
        var existing = findById(schema.plural, formContext.id);
        Object.assign(existing, values);
      } else {
        values.id = uid(PREFIX[formContext.entityType]);
        data[schema.plural].push(values);
      }
      markDirty();
      persistLocal();
      closeModal();
      renderAll();
      toast(schema.label + ' saved');
    });

    document.addEventListener('keydown', function (ev) {
      if (ev.key === 'Escape') closeModal();
    });
  }

  document.addEventListener('DOMContentLoaded', init);
})();
