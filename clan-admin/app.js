"use strict";
/* ============================================================
   لوحة تحكم مدير عشيرة المخارجة - تجنينت (العطف)
   - تعمل محلياً ببيانات تجريبية واقعية.
   - عند ربط Supabase أو Firebase تتزامن الإعدادات والأعضاء لحظياً
     مع تطبيق Flutter (نفس جداول app_config / media / members).
   ============================================================ */

const LS_STATE = "clanAdminState_v1";
const LS_CLOUD = "clanAdminCloud_v1";

const BRANCHES = [
  "فرع تجنينت الشرقي",
  "فرع العطف الغربي",
  "فرع النخيل",
  "عائلات خارج البلدة",
];

function minutesAgo(min) { return new Date(Date.now() - min * 60000).toISOString(); }
function daysAgo(d) { return new Date(Date.now() - d * 86400000).toISOString(); }
function fmtDate(iso) {
  const d = new Date(iso);
  if (isNaN(d)) return "—";
  return d.toLocaleString("ar-DZ", { year: "numeric", month: "short", day: "numeric", hour: "numeric", minute: "2-digit" });
}
function relTime(iso) {
  const diff = Date.now() - new Date(iso).getTime();
  const m = Math.floor(diff / 60000);
  if (m < 1) return "الآن";
  if (m < 60) return `قبل ${m} دقيقة`;
  const h = Math.floor(m / 60);
  if (h < 24) return `قبل ${h} ساعة`;
  const d = Math.floor(h / 24);
  if (d === 1) return "أمس";
  return `قبل ${d} يوم`;
}
function isToday(iso) {
  const d = new Date(iso), n = new Date();
  return d.getFullYear() === n.getFullYear() && d.getMonth() === n.getMonth() && d.getDate() === n.getDate();
}
function uid() { return Math.random().toString(36).slice(2, 10) + Date.now().toString(36); }
function esc(s) { return String(s == null ? "" : s).replace(/[&<>"']/g, c => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c])); }

/* ------------------------- البيانات الافتراضية ------------------------- */
function defaultState() {
  return {
    config: {
      title: "عشيرة المخارجة - تجنينت",
      subtitle: "تطبيق التواصل والذاكرة والتراث",
      shortName: "م",
      heroTitle: "أهلاً بكم في تطبيق عشيرة المخارجة (تجنينت)",
      heroSubtitle: "ذاكرة العشيرة، عائلاتها، مجلسها، وتاريخ وادي مزاب في مكان واحد.",
      announcement: "ينعقد الجمع العام لأبناء العشيرة يوم الجمعة القادم بعد صلاة العصر في دار العشيرة بتجنينت.",
      councilNotice: "المجلس يدعو كل الفروع لحضور اجتماع التنسيق الأسبوعي في دار العشيرة.",
      townIntro: "تجنينت (العطف) بلدة قديمة من بلدات وادي مزاب بغرداية، بُنيت على شكل هرمي حول مسجدها العتيق، وتُعرف بأزقتها الضيقة وواحات نخيلها ونظامها المائي العريق.",
      iconUrl: "assets/hero.jpg",
      splashUrl: "assets/hero.jpg",
      updatedAt: new Date().toISOString(),
    },
    media: [
      { id: "hero", url: "assets/hero.jpg", title: "بانوراما تجنينت القديمة", kind: "hero", sort: 1 },
      { id: "tour-map", url: "assets/tour.jpg", title: "خريطة الجولة داخل البلدة", kind: "tour", sort: 2 },
      { id: "programs", url: "assets/tour.jpg", title: "بنر برامج العشيرة", kind: "program", sort: 3 },
    ],
    members: [
      { id: uid(), name: "سليمان بن عمر المخارجي", branch: BRANCHES[0], role: "شيخ العشيرة", phone: "0661 24 18 40", status: "approved", createdAt: daysAgo(180), lastSeenAt: minutesAgo(4), online: true },
      { id: uid(), name: "إبراهيم بن يوسف", branch: BRANCHES[0], role: "نائب الشيخ", phone: "0550 37 92 11", status: "approved", createdAt: daysAgo(175), lastSeenAt: minutesAgo(12), online: true },
      { id: uid(), name: "مسعود بن علي", branch: BRANCHES[1], role: "أمين الصندوق", phone: "0770 88 45 63", status: "approved", createdAt: daysAgo(170), lastSeenAt: minutesAgo(31), online: true },
      { id: uid(), name: "يحيى بن محمد", branch: BRANCHES[3], role: "مقرر المجلس", phone: "0662 51 07 29", status: "approved", createdAt: daysAgo(165), lastSeenAt: minutesAgo(58), online: true },
      { id: uid(), name: "عبد الرحمن بن بابا", branch: BRANCHES[2], role: "عيّان المجلس", phone: "0559 64 20 81", status: "approved", createdAt: daysAgo(160), lastSeenAt: hoursAgo(3), online: false },
      { id: uid(), name: "يوسف بن إبراهيم", branch: BRANCHES[1], role: "عضو", phone: "0771 29 54 08", status: "approved", createdAt: daysAgo(96), lastSeenAt: hoursAgo(5), online: false },
      { id: uid(), name: "محمد بن الحاج مسعود", branch: BRANCHES[0], role: "عضو", phone: "0663 72 19 55", status: "approved", createdAt: daysAgo(74), lastSeenAt: hoursAgo(9), online: false },
      { id: uid(), name: "أحمد بن عبد الله", branch: BRANCHES[2], role: "عضو", phone: "0553 41 86 02", status: "approved", createdAt: daysAgo(41), lastSeenAt: daysAgo(1), online: false },
      { id: uid(), name: "حاج عمر بن سليمان", branch: BRANCHES[3], role: "عضو", phone: "0667 05 33 97", status: "approved", createdAt: daysAgo(28), lastSeenAt: daysAgo(2), online: false },
      { id: uid(), name: "بلال بن يحيى", branch: BRANCHES[3], role: "عضو — فرع الجزائر العاصمة", phone: "0770 63 48 20", status: "pending", createdAt: minutesAgo(150), lastSeenAt: minutesAgo(150), online: false },
      { id: uid(), name: "خديجة بنت إبراهيم", branch: BRANCHES[1], role: "عضوة — لجنة الشباب والتعليم", phone: "0557 18 74 36", status: "pending", createdAt: minutesAgo(70), lastSeenAt: minutesAgo(70), online: true },
      { id: uid(), name: "أمين بن بابا", branch: BRANCHES[2], role: "عضو — ورشة الصناعات التقليدية", phone: "0661 90 25 74", status: "pending", createdAt: minutesAgo(25), lastSeenAt: minutesAgo(25), online: true },
    ],
    stats: { visitors: 2847, sessionsWeek: [182, 231, 205, 264, 318, 402, 356], updatedAt: new Date().toISOString() },
    syncLog: [
      { tag: "نشر", text: "نُشر العنوان الرئيسي «عشيرة المخارجة - تجنينت» إلى التطبيق", at: hoursAgo(2) },
      { tag: "صورة", text: "حُدّثت صورة بانوراما تجنينت في الواجهة", at: hoursAgo(6) },
    ],
  };
}
function hoursAgo(h) { return new Date(Date.now() - h * 3600000).toISOString(); }

function loadState() {
  try {
    const raw = localStorage.getItem(LS_STATE);
    if (raw) {
      const s = JSON.parse(raw);
      if (s && s.config && Array.isArray(s.members)) return s;
    }
  } catch (_) {}
  return defaultState();
}
function saveState() {
  try { localStorage.setItem(LS_STATE, JSON.stringify(state)); } catch (_) {}
}
let state = loadState();
let cloud = {
  provider: "off",
  supabaseUrl: "", supabaseAnonKey: "",
  firebaseApiKey: "", firebaseProjectId: "", firebaseDatabaseURL: "",
  client: null, realtimeAttached: false,
};
try {
  const saved = JSON.parse(localStorage.getItem(LS_CLOUD) || "null");
  if (saved) cloud = { ...cloud, ...saved, client: null, realtimeAttached: false };
  const cfg = window.CLAN_CLOUD_CONFIG || {};
  if (cfg.provider && cfg.provider !== "off" && (!saved || saved.provider === "off")) {
    cloud.provider = cfg.provider;
    cloud.supabaseUrl = cfg.supabaseUrl || "";
    cloud.supabaseAnonKey = cfg.supabaseAnonKey || "";
    cloud.firebaseApiKey = cfg.firebaseApiKey || "";
    cloud.firebaseProjectId = cfg.firebaseProjectId || "";
    cloud.firebaseDatabaseURL = cfg.firebaseDatabaseURL || "";
  }
} catch (_) {}
function saveCloud() {
  const { client, realtimeAttached, ...rest } = cloud;
  try { localStorage.setItem(LS_CLOUD, JSON.stringify(rest)); } catch (_) {}
}

/* ------------------------- أدوات واجهة ------------------------- */
const $ = sel => document.querySelector(sel);
const $$ = sel => Array.from(document.querySelectorAll(sel));
function toast(msg, gold) {
  const t = document.createElement("div");
  t.className = "toast" + (gold ? " gold" : "");
  t.innerHTML = `<span>${esc(msg)}</span>`;
  $("#toastWrap").appendChild(t);
  setTimeout(() => { t.style.opacity = "0"; t.style.transition = ".3s"; setTimeout(() => t.remove(), 320); }, 3400);
}
function logSync(tag, text) {
  state.syncLog.unshift({ tag, text, at: new Date().toISOString() });
  state.syncLog = state.syncLog.slice(0, 30);
  renderSyncLog(); saveState();
}
function fileToDataUrl(file) {
  return new Promise((res, rej) => {
    const r = new FileReader();
    r.onload = () => res(r.result);
    r.onerror = rej;
    r.readAsDataURL(file);
  });
}
/* صورة مصغّرة مضغوطة حتى لا تمتلئ الذاكرة المحلية */
async function compressImage(file, max = 1200, quality = 0.82) {
  const dataUrl = await fileToDataUrl(file);
  const img = new Image();
  await new Promise((res, rej) => { img.onload = res; img.onerror = rej; img.src = dataUrl; });
  const scale = Math.min(1, max / Math.max(img.width, img.height));
  const w = Math.round(img.width * scale), h = Math.round(img.height * scale);
  const c = document.createElement("canvas"); c.width = w; c.height = h;
  c.getContext("2d").drawImage(img, 0, 0, w, h);
  const isPngIcon = /png/i.test(file.type || "");
  return c.toDataURL(isPngIcon ? "image/png" : "image/jpeg", quality);
}

/* ------------------------- التنقّل ------------------------- */
const PAGE_META = {
  dashboard: ["الإحصائيات المباشرة", "نظرة حية على أعضاء العشيرة وزوار التطبيق"],
  branding: ["صورة التطبيق والعنوان الرئيسي", "غيّر الأيقونة الخارجية والعنوان الأعلى — يصل التطبيق فوراً"],
  images: ["مدير الصور التوضيحية", "بنرات الوسط وبطاقات الجولة والبرامج"],
  content: ["محرر النصوص والمحتوى", "عدّل أي نص وانشره في التطبيق دون كود"],
  members: ["الأعضاء المسجلون والمتصلون", "بحث وفلترة واعتماد الأعضاء الجدد"],
  access: ["الرابط المستقل وكود QR", "افتح هذه اللوحة من أي جهاز بمسح الكود"],
  cloud: ["قاعدة البيانات السحابية", "اربط Supabase أو Firebase للمزامنة الحية مع التطبيق"],
};
function gotoPage(name) {
  $$(".page").forEach(p => p.classList.toggle("active", p.dataset.pagePanel === name));
  $$(".nav-btn").forEach(b => b.classList.toggle("active", b.dataset.page === name));
  const meta = PAGE_META[name];
  if (meta) { $("#pageTitle").textContent = meta[0]; $("#pageSub").textContent = meta[1]; }
  closeSidebarMobile();
  window.scrollTo({ top: 0, behavior: "smooth" });
}
function closeSidebarMobile() { $("#sidebar").classList.remove("open"); $("#scrim").classList.remove("show"); }

/* ------------------------- لوحة الإحصائيات ------------------------- */
function renderKPIs() {
  const total = state.members.length;
  const online = state.members.filter(m => m.online).length;
  const pending = state.members.filter(m => m.status === "pending").length;
  const todayNew = state.members.filter(m => isToday(m.createdAt)).length;
  $("#kpiMembers").textContent = total;
  $("#kpiMembersSub").textContent = `${BRANCHES.length} فروع عائلية`;
  $("#kpiOnline").textContent = online;
  $("#kpiOnlineSub").textContent = pending ? `${pending} بانتظار الاعتماد` : "الكل معتمد";
  const week = state.stats.sessionsWeek;
  const weekTotal = week.reduce((a, b) => a + b, 0);
  $("#kpiVisitors").textContent = state.stats.visitors.toLocaleString("ar-DZ");
  $("#kpiVisitorsSub").textContent = `${weekTotal.toLocaleString("ar-DZ")} جلسة هذا الأسبوع`;
  $("#kpiNew").textContent = todayNew;
  $("#kpiNewSub").textContent = pending ? `${pending} بانتظار المراجعة` : "لا انتظار الآن";
  const badge = $("#navNewBadge");
  if (pending > 0) { badge.textContent = pending; badge.classList.remove("hidden"); }
  else badge.classList.add("hidden");

  // رسم أعمدة النشاط
  const days = ["الأحد", "الإثنين", "الثلاثاء", "الأربعاء", "الخميس", "الجمعة", "السبت"];
  const todayIdx = new Date().getDay();
  const max = Math.max(...week, 1);
  $("#activityBars").innerHTML = week.map((v, i) => {
    const dayIdx = (todayIdx - 6 + i + 7) % 7;
    const isTodayBar = i === week.length - 1;
    return `<div class="bar${isTodayBar ? " gold" : ""}"><b>${v}</b><i style="height:${Math.round((v / max) * 100)}%"></i><span>${days[dayIdx]}</span></div>`;
  }).join("");
  $("#activityTotalChip").textContent = `${weekTotal.toLocaleString("ar-DZ")} جلسة / 7 أيام`;

  // المتصلون الآن
  const onlineMembers = state.members.filter(m => m.online);
  $("#onlineList").innerHTML = onlineMembers.length
    ? onlineMembers.slice(0, 5).map(m => `<li><span class="avatar">${esc((m.name || "؟").trim()[0])}</span><span>${esc(m.name)}</span><small>${esc(m.branch)}</small></li>`).join("")
    : `<li>لا يوجد متصل حالياً</li>`;

  // أحدث التسجيلات
  const recent = [...state.members].sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt)).slice(0, 5);
  $("#newFeed").innerHTML = recent.length ? recent.map(m => `
    <li>
      <span class="avatar">${esc((m.name || "؟").trim()[0])}</span>
      <div><strong>${esc(m.name)}</strong><small>${esc(m.branch)} • ${esc(m.phone || "")}</small></div>
      <div class="when"><span class="new-tag">${m.status === "pending" ? "جديد" : "مسجل"}</span><small>${relTime(m.createdAt)}</small></div>
    </li>`).join("")
    : `<li>لا توجد تسجيلات بعد</li>`;
}

/* ------------------------- معاينة الهاتف ------------------------- */
function renderPreview() {
  const c = state.config;
  $("#brandTitle").textContent = c.title;
  $("#brandMark").textContent = c.shortName || "م";
  $("#pvTitle").textContent = c.title;
  $("#pvSubtitle").textContent = c.subtitle;
  $("#pvHeroTitle").textContent = c.heroTitle;
  $("#pvHeroSubtitle").textContent = c.heroSubtitle;
  const heroMedia = [...state.media].sort((a, b) => a.sort - b.sort)[0];
  const heroUrl = heroMedia ? heroMedia.url : c.iconUrl;
  $("#pvHero").src = heroUrl;
  $("#pvIcon").src = c.iconUrl;
  $("#iconPrevLg").src = c.iconUrl;
  $("#iconPrevMd").src = c.iconUrl;
  $("#iconPrevSm").src = c.iconUrl;
  $("#splashPrev").src = c.splashUrl;
  $("#inTitle").value = c.title;
  $("#inSubtitle").value = c.subtitle;
  $("#inShortName").value = c.shortName || "";
}

/* ------------------------- العلامة التجارية ------------------------- */
function publishConfig(partial, tag, text) {
  Object.assign(state.config, partial, { updatedAt: new Date().toISOString() });
  state.config.updatedAt = new Date().toISOString();
  saveState(); renderPreview();
  cloudPushConfig();
  logSync(tag || "نشر", text || "حُدّثت إعدادات التطبيق");
}

$("#brandingForm").addEventListener("submit", e => {
  e.preventDefault();
  const title = $("#inTitle").value.trim();
  const subtitle = $("#inSubtitle").value.trim();
  const shortName = $("#inShortName").value.trim();
  if (!title) { toast("⚠️ اكتب العنوان الرئيسي أولاً"); return; }
  publishConfig({ title, subtitle, shortName }, "عنوان", `تغيّر العنوان الرئيسي إلى «${title}»`);
  toast("✅ نُشر العنوان الجديد في التطبيق مباشرة");
});

async function handleIconFile(file) {
  if (!file) return;
  const url = await compressImage(file, 1024);
  publishConfig({ iconUrl: url }, "أيقونة", "حُدّثت صورة التطبيق الخارجية (الأيقونة)");
  toast("✅ حُدّثت أيقونة التطبيق الخارجية");
}
$("#iconInput").addEventListener("change", e => handleIconFile(e.target.files[0]));
$("#applyIconUrl").addEventListener("click", () => {
  const v = $("#iconUrl").value.trim();
  if (!v) { toast("⚠️ الصق رابط الصورة أولاً"); return; }
  publishConfig({ iconUrl: v }, "أيقونة", "حُدّثت أيقونة التطبيق من رابط خارجي");
  toast("✅ طُبقت صورة الأيقونة من الرابط");
});
$("#resetIcon").addEventListener("click", () => {
  publishConfig({ iconUrl: "assets/hero.jpg" }, "أيقونة", "استُعيدت الأيقونة الافتراضية");
  toast("↩️ استُعيدت الصورة الافتراضية");
});

async function handleSplashFile(file) {
  if (!file) return;
  const url = await compressImage(file, 1400);
  publishConfig({ splashUrl: url }, "افتتاح", "حُدّثت صورة شاشة الافتتاح");
  toast("✅ حُدّثت صورة شاشة الافتتاح");
}
$("#splashInput").addEventListener("change", e => handleSplashFile(e.target.files[0]));
$("#applySplashUrl").addEventListener("click", () => {
  const v = $("#splashUrl").value.trim();
  if (!v) { toast("⚠️ الصق رابط الصورة أولاً"); return; }
  publishConfig({ splashUrl: v }, "افتتاح", "حُدّثت صورة الافتتاح من رابط خارجي");
  toast("✅ طُبّقت صورة الافتتاح");
});

/* سحب وإفلات على صناديق الرفع */
[["iconInput", ".drop[for=iconInput]"], ["splashInput", ".drop[for=splashInput]"]].forEach(([inputId, sel]) => {
  const el = document.querySelector(sel);
  if (!el) return;
  ["dragover", "dragenter"].forEach(ev => el.addEventListener(ev, e => { e.preventDefault(); el.style.background = "var(--gold-soft)"; }));
  ["dragleave", "drop"].forEach(ev => el.addEventListener(ev, e => { e.preventDefault(); el.style.background = ""; }));
  el.addEventListener("drop", e => {
    const f = e.dataTransfer.files && e.dataTransfer.files[0];
    if (f) handleIconFile === null; // no-op guard
    if (f) (inputId === "iconInput" ? handleIconFile(f) : handleSplashFile(f));
  });
});

/* ------------------------- مدير الصور ------------------------- */
const MEDIA_KINDS = { hero: "صورة رئيسية (وسط الشاشة)", tour: "بطاقة جولة", program: "بنر برنامج", banner: "بنر عام" };
function renderMedia() {
  const grid = $("#imageGrid");
  const items = [...state.media].sort((a, b) => a.sort - b.sort);
  grid.innerHTML = items.map((m, idx) => `
    <article class="img-card" data-id="${esc(m.id)}">
      <img src="${esc(m.url)}" alt="${esc(m.title)}">
      <div class="body">
        <input class="m-title" value="${esc(m.title)}" placeholder="عنوان الصورة">
        <select class="m-kind">${Object.entries(MEDIA_KINDS).map(([k, label]) => `<option value="${k}" ${m.kind === k ? "selected" : ""}>${label}</option>`).join("")}</select>
        <input class="m-url" dir="ltr" value="${esc(m.url.startsWith("data:") ? "" : m.url)}" placeholder="رابط الصورة (أو ارفع ملفاً)">
        <div class="ops">
          <button type="button" class="op-btn" data-op="up" ${idx === 0 ? "disabled" : ""}>⬆️ تقديم</button>
          <button type="button" class="op-btn" data-op="down" ${idx === items.length - 1 ? "disabled" : ""}>⬇️ تأخير</button>
          <label class="op-btn" style="cursor:pointer">⬆️ رفع<input type="file" class="m-file" accept="image/*" hidden></label>
          <button type="button" class="op-btn warn" data-op="del">🗑️ حذف</button>
        </div>
      </div>
    </article>`).join("");

  grid.querySelectorAll(".img-card").forEach(card => {
    const id = card.dataset.id;
    const item = state.media.find(x => x.id === id);
    if (!item) return;
    card.querySelector(".m-title").addEventListener("change", e => { item.title = e.target.value; commitMedia("تعديل صورة", `عُدّل عنوان الصورة «${item.title}»`); });
    card.querySelector(".m-kind").addEventListener("change", e => { item.kind = e.target.value; commitMedia("تصنيف", `صُنّفت «${item.title}» كنوع ${MEDIA_KINDS[item.kind]}`); });
    card.querySelector(".m-url").addEventListener("change", e => {
      const v = e.target.value.trim();
      if (v) { item.url = v; commitMedia("صورة", `استُبدلت صورة «${item.title}» برابط جديد`); }
    });
    card.querySelector(".m-file").addEventListener("change", async e => {
      const f = e.target.files[0]; if (!f) return;
      item.url = await compressImage(f, 1200);
      commitMedia("صورة", `رُفعت صورة جديدة لـ«${item.title}»`);
      toast("✅ رُفعت الصورة الجديدة");
    });
    card.querySelectorAll("[data-op]").forEach(btn => btn.addEventListener("click", () => {
      const op = btn.dataset.op;
      const sorted = [...state.media].sort((a, b) => a.sort - b.sort);
      const i = sorted.findIndex(x => x.id === id);
      if (op === "del") {
        if (state.media.length <= 1) { toast("⚠️ يجب بقاء صورة واحدة على الأقل"); return; }
        state.media = state.media.filter(x => x.id !== id);
        commitMedia("حذف", `حُذفت صورة «${item.title}»`, true);
        return;
      }
      const j = op === "up" ? i - 1 : i + 1;
      if (j < 0 || j >= sorted.length) return;
      const tmp = sorted[i].sort; sorted[i].sort = sorted[j].sort; sorted[j].sort = tmp;
      commitMedia("ترتيب", `أُعيد ترتيب الصور في الوسط`, true);
    }));
  });
}
function commitMedia(tag, text, rerender) {
  saveState(); renderPreview();
  if (rerender) renderMedia();
  else renderMedia();
  cloudPushMedia();
  logSync(tag, text);
}
$("#addImageBtn").addEventListener("click", () => {
  const next = state.media.length ? Math.max(...state.media.map(m => m.sort)) + 1 : 1;
  state.media.push({ id: uid(), url: "assets/hero.jpg", title: "صورة توضيحية جديدة", kind: "banner", sort: next });
  commitMedia("صورة", "أُضيفت صورة توضيحية جديدة في الوسط", true);
  toast("🖼️ أُضيفت صورة جديدة — ارفع لها صورة الآن");
});

/* ------------------------- محرر النصوص ------------------------- */
const CONTENT_FIELDS = [
  { key: "heroTitle", label: "عنوان الترحيب الرئيسي (وسط الشاشة)", area: false },
  { key: "heroSubtitle", label: "النص تحت عنوان الترحيب", area: true },
  { key: "announcement", label: "نص الإعلان / التنبيه", area: true },
  { key: "councilNotice", label: "تنبيه المجلس", area: true },
  { key: "townIntro", label: "نبذة تجنينت (العطف) التاريخية", area: true },
];
function renderContentForm() {
  $("#contentForm").innerHTML = CONTENT_FIELDS.map(f => `
    <label class="field"><span>${esc(f.label)}</span>
      ${f.area
        ? `<textarea class="c-field" data-key="${f.key}">${esc(state.config[f.key] || "")}</textarea>`
        : `<input class="c-field" data-key="${f.key}" value="${esc(state.config[f.key] || "")}">`}
    </label>`).join("");
  $$(".c-field").forEach(inp => inp.addEventListener("input", () => {
    $("#contentDirtyChip").textContent = "توجد تعديلات غير منشورة";
    $("#contentDirtyChip").style.background = "#FDECEA";
    $("#contentDirtyChip").style.color = "var(--red)";
  }));
}
$("#publishContentBtn").addEventListener("click", () => {
  const partial = {};
  $$(".c-field").forEach(inp => { partial[inp.dataset.key] = inp.value.trim(); });
  publishConfig(partial, "نصوص", "نُشرت تعديلات المحتوى والنصوص في التطبيق");
  $("#contentDirtyChip").textContent = "كل التعديلات منشورة";
  $("#contentDirtyChip").style.background = "";
  $("#contentDirtyChip").style.color = "";
  toast("✅ نُشرت النصوص في التطبيق مباشرة");
});

/* ------------------------- الأعضاء ------------------------- */
function statusMeta(m) {
  if (m.online) return `<span class="status online"><i class="dot green"></i> متصل الآن</span>`;
  if (m.status === "pending") return `<span class="status pending"><i class="dot amber"></i> بانتظار الاعتماد</span>`;
  return `<span class="status approved">معتمد • آخر ظهور ${relTime(m.lastSeenAt)}</span>`;
}
function renderMembers() {
  const q = ($("#memberSearch").value || "").trim().toLowerCase();
  const st = $("#memberFilterStatus").value;
  const br = $("#memberFilterBranch").value;
  let list = [...state.members].sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt));
  if (st === "online") list = list.filter(m => m.online);
  else if (st === "pending") list = list.filter(m => m.status === "pending");
  else if (st === "approved") list = list.filter(m => m.status === "approved");
  else if (st === "new") list = list.filter(m => isToday(m.createdAt));
  if (br !== "all") list = list.filter(m => m.branch === br);
  if (q) list = list.filter(m => (m.name + " " + (m.phone || "") + " " + m.branch + " " + (m.role || "")).toLowerCase().includes(q));

  $("#membersCountText").textContent = `${state.members.length} عضو مسجل • ${state.members.filter(m => m.online).length} متصل الآن • ${list.length} معروض`;
  $("#membersBody").innerHTML = list.map(m => `
    <tr data-id="${esc(m.id)}">
      <td><div class="member-cell"><span class="avatar">${esc((m.name || "?").trim()[0])}</span><div><strong>${esc(m.name)}</strong><small>${esc(m.id.slice(0, 6))}</small></div></div></td>
      <td>${esc(m.branch)}</td>
      <td>${esc(m.role || "عضو")}</td>
      <td dir="ltr" style="text-align:right">${esc(m.phone || "—")}</td>
      <td>${fmtDate(m.createdAt)}</td>
      <td>${m.online ? "الآن" : relTime(m.lastSeenAt)}</td>
      <td>${statusMeta(m)}</td>
      <td><div class="row-ops">
        ${m.status === "pending" ? `<button class="op-btn" data-act="approve" title="اعتماد العضو">✅ اعتماد</button>` : ""}
        <button class="op-btn" data-act="toggleOnline" title="تبديل حالة الاتصال">${m.online ? "إظهار غير متصل" : "إظهار متصل"}</button>
        <button class="op-btn warn" data-act="del" title="حذف العضو">🗑️</button>
      </div></td>
    </tr>`).join("");
  $("#membersEmpty").classList.toggle("hidden", list.length > 0);

  $$("#membersBody [data-act]").forEach(btn => btn.addEventListener("click", () => {
    const id = btn.closest("tr").dataset.id;
    const m = state.members.find(x => x.id === id);
    if (!m) return;
    if (btn.dataset.act === "approve") { m.status = "approved"; toast(`✅ اعتُمد العضو «${m.name}»`); logSync("عضو", `اعُتمد تسجيل ${m.name}`); }
    if (btn.dataset.act === "toggleOnline") { m.online = !m.online; if (!m.online) m.lastSeenAt = new Date().toISOString(); }
    if (btn.dataset.act === "del") {
      if (!confirm(`حذف العضو «${m.name}» نهائياً؟`)) return;
      state.members = state.members.filter(x => x.id !== id);
      toast("🗑️ حُذف العضو من السجل");
    }
    saveState(); renderMembers(); renderKPIs(); cloudPushMembers();
  }));
}
/* زر محاكاة: عضو جديد يسجّل في التطبيق الآن (للعرض الحي) */
const SIM_NAMES = ["سفيان بن عمر", "أيوب بن يوسف", "إسلام بن مسعود", "ريان بن بابا", "أسامة بن يحيى", "نور الدين بن أحمد"];
$("#simRegisterBtn").addEventListener("click", () => {
  const name = SIM_NAMES[Math.floor(Math.random() * SIM_NAMES.length)];
  const branch = BRANCHES[Math.floor(Math.random() * BRANCHES.length)];
  const m = {
    id: uid(), name, branch, role: "عضو", status: "pending",
    phone: "0" + ["661", "550", "770", "557", "663"][Math.floor(Math.random() * 5)] + " " + (10 + Math.floor(Math.random() * 89)) + " " + (10 + Math.floor(Math.random() * 89)),
    createdAt: new Date().toISOString(), lastSeenAt: new Date().toISOString(), online: true,
  };
  state.members.unshift(m);
  saveState(); renderMembers(); renderKPIs(); cloudPushMembers();
  logSync("تسجيل", `سُجّل عضو جديد: ${name} (${branch})`);
  toast(`🆕 تسجيل جديد: ${name} — ${branch}`, true);
  gotoPage("dashboard");
});

/* ------------------------- الرابط وكود QR ------------------------- */
/* روابط عامة على الإنترنت حتى يعمل QR على الهاتف.
   - عند النشر على GitHub Pages: adh056988-art.github.io/abdou-dh/clan-admin/
   - أضف رابطاً مخصصاً اختيارياً في config.js: CLAN_PUBLIC_URL */
function publicBase() {
  const cfg = window.CLAN_PUBLIC_URL || window.CLAN_CLOUD_CONFIG && window.CLAN_CLOUD_CONFIG.publicUrl || "";
  if (cfg) return String(cfg).replace(/\/$/, "");
  const h = location.hostname;
  if (h && h !== "127.0.0.1" && h !== "localhost") return location.origin;
  return "https://adh056988-art.github.io/abdou-dh";
}
function adminUrl() {
  const base = publicBase();
  return /github\.io$|github\.io\//.test(base) || base.includes("github.io")
    ? base.replace(/\/?$/, "") + (base.endsWith("/clan-admin") ? "/" : "/clan-admin/")
    : base + "/clan-admin/";
}
function memberAppUrl() {
  const base = publicBase();
  return base.endsWith("/clan-admin") ? base.slice(0, -11) + "/" : base + "/";
}
let qrTarget = "admin";
function qrImageUrl(target) {
  const dest = target === "app" ? memberAppUrl() : adminUrl();
  return "https://api.qrserver.com/v1/create-qr-code/?size=420x420&margin=8&color=123E45&bgcolor=ffffff&data=" + encodeURIComponent(dest);
}
function renderAccess() {
  $("#directUrl").value = adminUrl();
  $("#appUrl").value = memberAppUrl();
  $("#qrImg").src = qrImageUrl(qrTarget);
  $("#qrLabel").textContent = qrTarget === "admin" ? "لوحة تحكم مدير عشيرة المخارجة" : "تطبيق عشيرة المخارجة - تجنينت";
}
$$(".seg-btn[data-qr-target]").forEach(b => b.addEventListener("click", () => {
  qrTarget = b.dataset.qrTarget;
  $$(".seg-btn[data-qr-target]").forEach(x => x.classList.toggle("active", x === b));
  renderAccess();
}));
$("#copyUrlBtn").addEventListener("click", async () => {
  try { await navigator.clipboard.writeText($("#directUrl").value); toast("✅ نُسخ الرابط — الصقه أينما تريد"); }
  catch (_) { $("#directUrl").select(); document.execCommand("copy"); toast("✅ نُسخ الرابط"); }
});
$("#copyAppUrlBtn").addEventListener("click", async () => {
  try { await navigator.clipboard.writeText($("#appUrl").value); toast("✅ نُسخ رابط التطبيق"); }
  catch (_) { toast("⚠️ تعذّر النسخ التلقائي"); }
});
$("#downloadQrBtn").addEventListener("click", () => {
  const a = document.createElement("a");
  a.href = qrImageUrl(qrTarget); a.download = "clan-admin-qr.png"; a.target = "_blank";
  document.body.appendChild(a); a.click(); a.remove();
  toast("⬇️ يُحمّل كود QR الآن");
});
$("#regenQrBtn").addEventListener("click", () => { renderAccess(); toast("↻ أُعيد إنشاء كود QR"); });

/* ------------------------- سجل المزامنة ------------------------- */
function renderSyncLog() {
  const el = $("#syncLog");
  if (!el) return;
  el.innerHTML = state.syncLog.length ? state.syncLog.map(l => `
    <li><span class="tag">${esc(l.tag)}</span><span>${esc(l.text)}</span><small>${relTime(l.at)}</small></li>`).join("")
    : `<li>لا توجد عمليات نشر بعد</li>`;
}

/* ------------------------- السحابة ------------------------- */
function setCloudUI() {
  const p = cloud.provider || "off";
  $$(".seg-btn[data-provider]").forEach(b => b.classList.toggle("active", b.dataset.provider === p));
  $$("[data-cloud-panel]").forEach(panel => panel.classList.toggle("hidden", panel.dataset.cloudPanel !== p));
  const statusStrong = $("#cloudStatus strong");
  const statusText = $("#cloudStatusText");
  const dot = $("#cloudStatus .dot");
  const chip = $("#cloudChip");
  if (p === "supabase") {
    statusStrong.textContent = "Supabase متصل"; statusText.textContent = cloud.supabaseUrl || "بانتظار الرابط";
    dot.className = "dot green pulse"; chip.textContent = "Supabase — مزامنة حية";
  } else if (p === "firebase") {
    statusStrong.textContent = "Firebase متصل"; statusText.textContent = cloud.firebaseProjectId || "بانتظار المشروع";
    dot.className = "dot green pulse"; chip.textContent = "Firebase — مزامنة حية";
  } else {
    statusStrong.textContent = "وضع محلي تجريبي"; statusText.textContent = "فعّل السحابة من تبويب قاعدة البيانات";
    dot.className = "dot amber"; chip.textContent = "محلي الآن";
  }
  $("#sbUrl").value = cloud.supabaseUrl || ""; $("#sbKey").value = cloud.supabaseAnonKey || "";
  $("#fbKey").value = cloud.firebaseApiKey || ""; $("#fbProject").value = cloud.firebaseProjectId || ""; $("#fbUrl").value = cloud.firebaseDatabaseURL || "";
}
$$(".seg-btn[data-provider]").forEach(b => b.addEventListener("click", () => {
  cloud.provider = b.dataset.provider; saveCloud(); setCloudUI(); teardownRealtime();
  if (b.dataset.provider === "supabase" && cloud.supabaseUrl && cloud.supabaseAnonKey) initSupabase(true);
  if (b.dataset.provider === "firebase" && cloud.firebaseDatabaseURL) initFirebase(true);
}));

async function cloudPushConfig() {
  if (cloud.provider === "supabase" && cloud.client) {
    await cloud.client.from("app_config").upsert({ id: "main", ...state.config, updated_at: new Date().toISOString() }, { onConflict: "id" });
  } else if (cloud.provider === "firebase" && cloud.firebaseDatabaseURL) {
    await fetch(cloud.firebaseDatabaseURL.replace(/\/$/, "") + "/app_config/main.json", { method: "PUT", headers: { "Content-Type": "application/json" }, body: JSON.stringify(state.config) });
  }
}
async function cloudPushMedia() {
  if (cloud.provider === "supabase" && cloud.client) {
    await cloud.client.from("media").delete().neq("id", "___none___");
    const rows = state.media.map(m => ({ id: m.id, url: m.url, title: m.title, kind: m.kind, sort_order: m.sort, updated_at: new Date().toISOString() }));
    if (rows.length) await cloud.client.from("media").upsert(rows, { onConflict: "id" });
  } else if (cloud.provider === "firebase" && cloud.firebaseDatabaseURL) {
    await fetch(cloud.firebaseDatabaseURL.replace(/\/$/, "") + "/media.json", { method: "PUT", headers: { "Content-Type": "application/json" }, body: JSON.stringify(state.media) });
  }
}
async function cloudPushMembers() {
  if (cloud.provider === "supabase" && cloud.client) {
    const rows = state.members.map(m => ({ id: m.id, name: m.name, branch: m.branch, role: m.role, phone: m.phone, status: m.status, created_at: m.createdAt, last_seen_at: m.lastSeenAt, online: !!m.online }));
    if (rows.length) await cloud.client.from("members").upsert(rows, { onConflict: "id" });
  } else if (cloud.provider === "firebase" && cloud.firebaseDatabaseURL) {
    await fetch(cloud.firebaseDatabaseURL.replace(/\/$/, "") + "/members.json", { method: "PUT", headers: { "Content-Type": "application/json" }, body: JSON.stringify(state.members) });
  }
}

function teardownRealtime() {
  if (cloud.client && cloud.client.removeChannel && cloud._channel) {
    try { cloud.client.removeChannel(cloud._channel); } catch (_) {}
    cloud._channel = null;
  }
  if (cloud._es) { try { cloud._es.close(); } catch (_) {} cloud._es = null; }
}

async function initSupabase(announce) {
  if (!window.supabase) { if (announce) toast("⚠️ تعذّر تحميل مكتبة Supabase — تحقق من الإنترنت"); return; }
  if (!cloud.supabaseUrl || !cloud.supabaseAnonKey) { if (announce) toast("⚠️ أدخل Project URL والمفتاح أولاً"); return; }
  try {
    cloud.client = window.supabase.createClient(cloud.supabaseUrl, cloud.supabaseAnonKey);
    // جلب الإعدادات الحالية من السحابة إن وجدت
    const { data: cfg } = await cloud.client.from("app_config").select("*").eq("id", "main").maybeSingle();
    if (cfg) {
      const { id, updated_at, ...rest } = cfg;
      state.config = { ...state.config, ...rest };
    }
    const { data: media } = await cloud.client.from("media").select("*").order("sort_order", { ascending: true });
    if (media && media.length) state.media = media.map(m => ({ id: m.id, url: m.url, title: m.title, kind: m.kind || "banner", sort: m.sort_order ?? 0 }));
    const { data: members } = await cloud.client.from("members").select("*").order("created_at", { ascending: false });
    if (members && members.length) state.members = members.map(m => ({ id: m.id, name: m.name, branch: m.branch, role: m.role || "عضو", phone: m.phone || "", status: m.status || "approved", createdAt: m.created_at, lastSeenAt: m.last_seen_at || m.created_at, online: !!m.online }));
    saveState(); fullRender();
    // بثّ حي: أي تسجيل جديد في التطبيق يصل اللوحة فوراً
    cloud._channel = cloud.client.channel("members-live")
      .on("postgres_changes", { event: "INSERT", schema: "public", table: "members" }, payload => {
        const m = payload.new;
        if (!state.members.some(x => x.id === m.id)) {
          state.members.unshift({ id: m.id, name: m.name, branch: m.branch, role: m.role || "عضو", phone: m.phone || "", status: m.status || "pending", createdAt: m.created_at, lastSeenAt: m.last_seen_at || m.created_at, online: !!m.online });
          saveState(); renderMembers(); renderKPIs();
          logSync("تسجيل", `عضو جديد من التطبيق: ${m.name}`);
          toast(`🆕 عضو جديد سجّل في التطبيق: ${m.name}`, true);
        }
      }).subscribe();
    if (announce) toast("✅ اتصلت بـ Supabase — المزامنة الحية مفعّلة مع التطبيق");
  } catch (e) {
    console.error(e);
    if (announce) toast("❌ تعذّر الاتصال بـ Supabase — تحقق من الرابط والمفتاح والجداول");
  }
}
async function initFirebase(announce) {
  if (!cloud.firebaseDatabaseURL) { if (announce) toast("⚠️ أدخل Database URL أولاً"); return; }
  const base = cloud.firebaseDatabaseURL.replace(/\/$/, "");
  try {
    const r1 = await fetch(base + "/app_config/main.json");
    if (r1.ok) { const cfg = await r1.json(); if (cfg) state.config = { ...state.config, ...cfg }; }
    const r2 = await fetch(base + "/members.json");
    if (r2.ok) { const mem = await r2.json(); if (mem && Object.keys(mem).length) state.members = Object.values(mem); }
    const r3 = await fetch(base + "/media.json");
    if (r3.ok) { const med = await r3.json(); if (med && Object.keys(med).length) state.media = Array.isArray(med) ? med : Object.values(med); }
    saveState(); fullRender();
    // بثّ حي عبر Server-Sent Events على عقدة members
    try {
      const es = new EventSource(base + "/members.json?ns=" + encodeURIComponent((cloud.firebaseDatabaseURL.match(/https:\/\/([^\.]+)/) || [])[1] || ""));
      es.onmessage = ev => {
        try {
          const parsed = JSON.parse(ev.data);
          if (parsed && parsed.data && typeof parsed.data === "object") {
            const incoming = Object.values(parsed.data);
            const fresh = incoming.filter(m => m && m.id && !state.members.some(x => x.id === m.id));
            if (fresh.length) {
              fresh.forEach(m => state.members.unshift(m));
              saveState(); renderMembers(); renderKPIs();
              fresh.forEach(m => logSync("تسجيل", `عضو جديد من التطبيق: ${m.name}`));
              toast(`🆕 ${fresh.length} عضو جديد سجّل في التطبيق`, true);
            }
          }
        } catch (_) {}
      };
      cloud._es = es;
    } catch (_) {}
    if (announce) toast("✅ اتصلت بـ Firebase — المزامنة الحية مفعّلة مع التطبيق");
  } catch (e) {
    console.error(e);
    if (announce) toast("❌ تعذّر الاتصال بـ Firebase — تحقق من Database URL وقواعد الأمان");
  }
}

$("#supabaseForm").addEventListener("submit", async e => {
  e.preventDefault();
  cloud.provider = "supabase";
  cloud.supabaseUrl = $("#sbUrl").value.trim();
  cloud.supabaseAnonKey = $("#sbKey").value.trim();
  saveCloud(); setCloudUI();
  await initSupabase(true);
  cloudPushConfig(); cloudPushMedia(); cloudPushMembers();
});
$("#firebaseForm").addEventListener("submit", async e => {
  e.preventDefault();
  cloud.provider = "firebase";
  cloud.firebaseApiKey = $("#fbKey").value.trim();
  cloud.firebaseProjectId = $("#fbProject").value.trim();
  cloud.firebaseDatabaseURL = $("#fbUrl").value.trim();
  saveCloud(); setCloudUI();
  await initFirebase(true);
  cloudPushConfig(); cloudPushMedia(); cloudPushMembers();
});
$("#disconnectCloudBtn").addEventListener("click", () => {
  cloud.provider = "off"; saveCloud(); teardownRealtime(); setCloudUI();
  toast("🔌 قُطع اتصال السحابة — عدت للوضع المحلي");
});
$("#exportJsonBtn").addEventListener("click", () => {
  const blob = new Blob([JSON.stringify(state, null, 2)], { type: "application/json" });
  const a = document.createElement("a");
  a.href = URL.createObjectURL(blob); a.download = "clan-admin-export.json"; a.click();
  URL.revokeObjectURL(a.href);
  toast("⬇️ صُدّرت كل البيانات كملف JSON");
});

/* ------------------------- تفاعلات عامة ------------------------- */
$$(".nav-btn").forEach(b => b.addEventListener("click", () => gotoPage(b.dataset.page)));
$$("[data-goto]").forEach(b => b.addEventListener("click", () => gotoPage(b.dataset.goto)));
$("#openSidebar").addEventListener("click", () => { $("#sidebar").classList.add("open"); $("#scrim").classList.add("show"); });
$("#closeSidebar").addEventListener("click", closeSidebarMobile);
$("#scrim").addEventListener("click", closeSidebarMobile);
$("#memberSearch").addEventListener("input", renderMembers);
$("#memberFilterStatus").addEventListener("change", renderMembers);
$("#memberFilterBranch").addEventListener("change", renderMembers);

function fullRender() {
  renderPreview(); renderKPIs(); renderMedia(); renderContentForm(); renderMembers(); renderAccess(); renderSyncLog(); setCloudUI();
}

/* ------------------------- بدء التشغيل ------------------------- */
(function init() {
  $("#memberFilterBranch").innerHTML = `<option value="all">كل الفروع</option>` + BRANCHES.map(b => `<option value="${esc(b)}">${esc(b)}</option>`).join("");
  fullRender();
  if (cloud.provider === "supabase" && cloud.supabaseUrl) initSupabase(false);
  if (cloud.provider === "firebase" && cloud.firebaseDatabaseURL) initFirebase(false);
  // نبض حي خفيف: كل 45 ثانية يتحدث «آخر ظهور» للمتصلين تجريبياً
  setInterval(() => { renderKPIs(); }, 45000);
  setTimeout(() => toast("👋 مرحباً بك في لوحة تحكم عشيرة المخارجة - تجنينت"), 500);
})();
