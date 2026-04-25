#!/usr/bin/env node
// ═══════════════════════════════════════════════════════════════════════════════
//  PhotoFinder (Camfex) — Live Backend API Health Check
// ═══════════════════════════════════════════════════════════════════════════════
//  Usage:  node tools/api_health_check.js
//  Requires: Node.js 18+ (uses native fetch)
//  No npm install needed!
// ═══════════════════════════════════════════════════════════════════════════════

// ── CONFIG ───────────────────────────────────────────────────────────────────
const BASE_URL = 'https://camfexbe.onrender.com/api/v1';

// 🔑 Option 1: Paste a valid Bearer token here directly
let AUTH_TOKEN = '';

// 🔑 Option 2: Auto-login — fill in your credentials and the script will fetch a token automatically
const LOGIN_EMAIL = 'dev@gmail.com';
const LOGIN_PASSWORD = 'dev12345';

// Timeout per request (ms) — Render free tier can be slow on cold starts
const TIMEOUT_MS = 15000;

// Use a known-safe dummy ID for :id params (valid MongoDB ObjectId format)
const DUMMY_ID = '6650a1b2c3d4e5f6a7b8c9d0';
const DUMMY_USER_ID = '6650a1b2c3d4e5f6a7b8c9d1';
const DUMMY_BOOKING_ID = '6650a1b2c3d4e5f6a7b8c9d2';

// ── ENDPOINT REGISTRY ────────────────────────────────────────────────────────
// Each entry: [method, path, access, description, body (for POST/PUT)]
const ENDPOINTS = [
  // ── Authentication ──
  ['POST', '/auth/register', 'Public', 'Register Client', { name: 'Test User', email: `test_${Date.now()}@example.com`, password: 'Test@12345', phone: '9999999999' }],
  ['POST', '/auth/register-photographer', 'Public', 'Register Photographer', { name: 'Test Photog', email: `photog_${Date.now()}@example.com`, password: 'Test@12345', phone: '8888888888' }],
  ['POST', '/auth/login', 'Public', 'Login', { email: 'test@example.com', password: 'Test@12345' }],
  ['GET', '/auth/me', 'Private', 'Get Current User', null],
  ['PUT', '/auth/update-profile', 'Private', 'Update Profile', { name: 'Audit Bot' }],
  ['PUT', '/auth/update-password', 'Private', 'Change Password', { currentPassword: 'OldPass123', newPassword: 'NewPass456' }],

  // ── Photographers ──
  ['GET', '/photographers', 'Public', 'List Photographers', null],
  ['GET', `/photographers/${DUMMY_ID}`, 'Public', 'Get Photographer by ID', null],
  ['GET', '/photographers/me/profile', 'Private', 'My Photographer Profile', null],
  ['GET', '/photographers/me/dashboard', 'Private', 'My Dashboard Stats', null],
  ['PUT', '/photographers/profile', 'Private', 'Update Photographer Profile', { specialization: 'Wedding', pricePerHour: 5000, location: 'Kolkata' }],
  ['POST', '/photographers/instagram', 'Private', 'Link Instagram', { accessToken: 'dummy_ig_token' }],
  ['GET', `/photographers/${DUMMY_ID}/instagram`, 'Public', 'Get Instagram Feed', null],

  // ── Packages ──
  ['GET', `/packages/photographer/${DUMMY_ID}`, 'Public', 'Packages by Photographer', null],
  ['GET', `/packages/${DUMMY_ID}`, 'Public', 'Get Package by ID', null],
  ['GET', '/packages/me', 'Private', 'My Packages', null],
  ['POST', '/packages', 'Private', 'Create Package', { name: 'Audit Pkg', description: 'Test', price: 1000, duration: '2 hours', features: ['test'] }],
  ['PUT', `/packages/${DUMMY_ID}`, 'Private', 'Update Package', { name: 'Updated Pkg' }],
  ['DELETE', `/packages/${DUMMY_ID}`, 'Private', 'Delete Package', null],

  // ── Bookings ──
  ['POST', '/bookings', 'Private', 'Create Booking', { photographerId: DUMMY_ID, date: '2026-06-15', eventType: 'Wedding', location: 'Mumbai', notes: 'API audit' }],
  ['GET', '/bookings', 'Private', 'List My Bookings', null],
  ['GET', `/bookings/${DUMMY_ID}`, 'Private', 'Get Booking by ID', null],
  ['PUT', `/bookings/${DUMMY_ID}`, 'Private', 'Update Booking Status', { status: 'confirmed' }],

  // ── Payments ──
  ['POST', '/payments/create-order', 'Private', 'Create Razorpay Order', { amount: 1000, currency: 'INR' }],
  ['POST', '/payments/verify', 'Private', 'Verify Payment', { razorpay_order_id: 'order_test', razorpay_payment_id: 'pay_test', razorpay_signature: 'sig_test' }],
  ['POST', '/payments/webhook', 'Public', 'Payment Webhook', { event: 'payment.captured' }],

  // ── Subscriptions ──
  ['GET', '/subscriptions/plans', 'Public', 'List Subscription Plans', null],
  ['GET', '/subscriptions/me', 'Private', 'My Subscription', null],
  ['POST', '/subscriptions/purchase', 'Private', 'Purchase Subscription', { planId: DUMMY_ID }],
  ['GET', '/subscriptions/history', 'Private', 'Subscription History', null],

  // ── Chat ──
  ['GET', '/chat/conversations', 'Private', 'List Conversations', null],
  ['GET', `/chat/${DUMMY_USER_ID}`, 'Private', 'Chat History with User', null],
  ['POST', '/chat', 'Private', 'Send Message', { receiverId: DUMMY_USER_ID, message: 'API health check ping' }],
  ['PUT', `/chat/${DUMMY_USER_ID}/read`, 'Private', 'Mark Chat Read', null],

  // ── Reviews ──
  ['GET', '/reviews', 'Public', 'List Reviews', null],
  ['POST', `/bookings/${DUMMY_BOOKING_ID}/reviews`, 'Private', 'Leave Review', { rating: 5, comment: 'Great photographer!' }],
  ['PUT', `/reviews/${DUMMY_ID}`, 'Private', 'Edit Review', { rating: 4, comment: 'Updated review' }],
  ['DELETE', `/reviews/${DUMMY_ID}`, 'Private', 'Delete Review', null],

  // ── Categories ──
  ['GET', '/categories', 'Public', 'List Categories', null],
  ['GET', '/categories/me/custom', 'Private', 'My Custom Categories', null],
  ['POST', '/categories', 'Private', 'Create Category', { name: 'Audit Category', slug: 'audit-cat', icon: 'camera' }],
  ['PUT', `/categories/${DUMMY_ID}`, 'Private', 'Update Category', { name: 'Updated Cat' }],
  ['DELETE', `/categories/${DUMMY_ID}`, 'Private', 'Delete Category', null],

  // ── Subscription Plans (Standalone) ──
  ['GET', '/plans', 'Public', 'List Plans', null],
  ['GET', `/plans/${DUMMY_ID}`, 'Public', 'Get Plan by ID', null],
  ['POST', '/admin/plans', 'Admin', 'Create Plan (Admin)', { name: 'Audit Plan', price: 999, duration: 30, features: ['test'] }],
  ['PUT', `/admin/plans/${DUMMY_ID}`, 'Admin', 'Update Plan (Admin)', { name: 'Updated Plan' }],
  ['DELETE', `/admin/plans/${DUMMY_ID}`, 'Admin', 'Delete Plan (Admin)', null],

  // ── Platform Settings ──
  ['GET', '/settings/public', 'Public', 'Public Settings', null],
  ['GET', '/settings', 'Admin', 'All Settings (Admin)', null],
  ['GET', '/settings/app_name', 'Admin', 'Get Setting by Key', null],
  ['POST', '/settings', 'Admin', 'Create Setting (Admin)', { key: 'audit_key', value: 'audit_val' }],
  ['PUT', '/settings/audit_key', 'Admin', 'Update Setting (Admin)', { value: 'updated' }],
  ['DELETE', '/settings/audit_key', 'Admin', 'Delete Setting (Admin)', null],

  // ── Event Types ──
  ['GET', '/event-types', 'Public', 'List Event Types', null],
  ['POST', '/event-types', 'Admin', 'Create Event Type (Admin)', { name: 'Audit Event' }],
  ['PUT', `/event-types/${DUMMY_ID}`, 'Admin', 'Update Event Type (Admin)', { name: 'Updated Event' }],
  ['DELETE', `/event-types/${DUMMY_ID}`, 'Admin', 'Delete Event Type (Admin)', null],

  // ── Admin ──
  ['GET', '/admin/stats', 'Admin', 'Platform Stats', null],
  ['GET', '/admin/users', 'Admin', 'List All Users', null],
  ['GET', '/admin/photographers', 'Admin', 'List All Photographers', null],
  ['PUT', `/admin/users/${DUMMY_ID}/status`, 'Admin', 'Toggle User Status', { active: true }],
  ['PUT', `/admin/photographers/${DUMMY_ID}/verify`, 'Admin', 'Verify Photographer', { verified: true }],
  ['PUT', `/admin/photographers/${DUMMY_ID}/trial`, 'Admin', 'Extend Trial', { days: 30 }],
  ['PUT', `/admin/subscriptions/${DUMMY_ID}`, 'Admin', 'Override Subscription', { status: 'active' }],
];

// ── HELPERS ──────────────────────────────────────────────────────────────────

function statusEmoji(code) {
  if (code >= 200 && code < 300) return '✅ Live';
  if (code === 401) return '⚠️  401 Needs Auth';
  if (code === 403) return '🔒 403 Forbidden';
  if (code === 404) return '❌ 404 Not Deployed';
  if (code === 400) return '⚠️  400 Bad Request';
  if (code === 422) return '⚠️  422 Validation';
  if (code >= 500) return '🔥 500 Server Crash';
  if (code === 0) return '⏱️  Timeout / Unreachable';
  return `❓ ${code} Unknown`;
}

function padRight(str, len) {
  const s = String(str);
  return s.length >= len ? s.substring(0, len) : s + ' '.repeat(len - s.length);
}

function padLeft(str, len) {
  const s = String(str);
  return s.length >= len ? s : ' '.repeat(len - s.length) + s;
}

async function pingEndpoint(method, path, access, body) {
  const url = `${BASE_URL}${path}`;
  const headers = { 'Content-Type': 'application/json' };

  const needsAuth = access !== 'Public';
  if (needsAuth && AUTH_TOKEN) {
    headers['Authorization'] = `Bearer ${AUTH_TOKEN}`;
  }

  const options = {
    method,
    headers,
    signal: AbortSignal.timeout(TIMEOUT_MS),
  };

  if (body && (method === 'POST' || method === 'PUT')) {
    options.body = JSON.stringify(body);
  }

  try {
    const response = await fetch(url, options);
    return response.status;
  } catch (err) {
    if (err.name === 'TimeoutError' || err.name === 'AbortError') {
      return 0; // Timeout
    }
    return -1; // Network error
  }
}

// ── MAIN ─────────────────────────────────────────────────────────────────────

async function main() {
  console.log('');
  console.log('═══════════════════════════════════════════════════════════════════════');
  console.log('  📡  Camfex Backend API Health Check');
  console.log(`  🌐  Target: ${BASE_URL}`);
  console.log(`  ⏱️   Timeout: ${TIMEOUT_MS / 1000}s per request`);
  console.log(`  📋  Total Endpoints: ${ENDPOINTS.length}`);
  console.log('═══════════════════════════════════════════════════════════════════════');
  console.log('');

  // Wake up the server (Render free tier cold start)
  console.log('  ⏳ Waking up server (cold start may take up to 30s)...');
  try {
    await fetch(`${BASE_URL}/auth/me`, { signal: AbortSignal.timeout(30000) });
  } catch (_) { /* ignore */ }
  console.log('  ✅ Server is awake.');

  // ── AUTO-LOGIN ──
  if (!AUTH_TOKEN && LOGIN_EMAIL !== 'PASTE_YOUR_EMAIL_HERE') {
    console.log(`  🔐 Attempting auto-login as ${LOGIN_EMAIL}...`);
    try {
      const loginRes = await fetch(`${BASE_URL}/auth/login`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ email: LOGIN_EMAIL, password: LOGIN_PASSWORD }),
        signal: AbortSignal.timeout(15000),
      });
      const loginData = await loginRes.json();
      const token = loginData.token || loginData.data?.token || loginData.accessToken;
      if (token) {
        AUTH_TOKEN = token;
        console.log('  ✅ Auto-login successful! Token acquired.');
      } else {
        console.log('  ⚠️  Login succeeded but no token found in response. Keys:', Object.keys(loginData));
      }
    } catch (e) {
      console.log(`  ❌ Auto-login failed: ${e.message}`);
    }
  }

  console.log(`  🔑  Auth Token: ${AUTH_TOKEN ? '✅ Provided' : '❌ NOT SET (Private routes will return 401)'}`);
  console.log('  Starting audit...\n');

  const results = [];
  let completed = 0;

  for (const [method, path, access, description, body] of ENDPOINTS) {
    completed++;
    const progress = `[${padLeft(completed, 2)}/${ENDPOINTS.length}]`;
    process.stdout.write(`  ${progress} ${padRight(method, 7)} ${path}...`);

    const statusCode = await pingEndpoint(method, path, access, body);
    const emoji = statusEmoji(statusCode);

    results.push({ method, path, access, description, statusCode, emoji });

    // Clear line and print result
    process.stdout.clearLine?.(0);
    process.stdout.cursorTo?.(0);
    console.log(`  ${progress} ${emoji}  ${padRight(method, 7)} ${path}`);
  }

  // ── SUMMARY TABLE ──
  console.log('\n');
  console.log('═══════════════════════════════════════════════════════════════════════════════════════════════════════════');
  console.log('  📊  AUDIT RESULTS SUMMARY');
  console.log('═══════════════════════════════════════════════════════════════════════════════════════════════════════════');

  const colMethod = 8;
  const colPath = 42;
  const colCode = 6;
  const colStatus = 24;
  const colDesc = 30;

  const divider = '─'.repeat(colMethod + colPath + colCode + colStatus + colDesc + 12);

  console.log(`  ${padRight('METHOD', colMethod)} │ ${padRight('ENDPOINT', colPath)} │ ${padRight('CODE', colCode)} │ ${padRight('STATUS', colStatus)} │ ${padRight('DESCRIPTION', colDesc)}`);
  console.log(`  ${divider}`);

  for (const r of results) {
    const code = r.statusCode === 0 ? 'T/O' : r.statusCode === -1 ? 'ERR' : String(r.statusCode);
    console.log(`  ${padRight(r.method, colMethod)} │ ${padRight(r.path, colPath)} │ ${padLeft(code, colCode)} │ ${padRight(r.emoji, colStatus)} │ ${padRight(r.description, colDesc)}`);
  }

  console.log(`  ${divider}`);

  // ── CATEGORY STATS ──
  const live = results.filter(r => r.statusCode >= 200 && r.statusCode < 300).length;
  const needsAuth = results.filter(r => r.statusCode === 401).length;
  const notFound = results.filter(r => r.statusCode === 404).length;
  const badReq = results.filter(r => r.statusCode === 400 || r.statusCode === 422).length;
  const serverErr = results.filter(r => r.statusCode >= 500).length;
  const forbidden = results.filter(r => r.statusCode === 403).length;
  const timeout = results.filter(r => r.statusCode === 0).length;
  const other = results.length - live - needsAuth - notFound - badReq - serverErr - forbidden - timeout;

  console.log('');
  console.log('  ┌─────────────────────────────────────────────┐');
  console.log(`  │  ✅ Live & Working:       ${padLeft(live, 3)} / ${results.length}              │`);
  console.log(`  │  ⚠️  401 Needs Auth:       ${padLeft(needsAuth, 3)} / ${results.length}              │`);
  console.log(`  │  ⚠️  400/422 Validation:   ${padLeft(badReq, 3)} / ${results.length}              │`);
  console.log(`  │  🔒 403 Forbidden:        ${padLeft(forbidden, 3)} / ${results.length}              │`);
  console.log(`  │  ❌ 404 Not Deployed:     ${padLeft(notFound, 3)} / ${results.length}              │`);
  console.log(`  │  🔥 5xx Server Errors:    ${padLeft(serverErr, 3)} / ${results.length}              │`);
  console.log(`  │  ⏱️  Timeouts:             ${padLeft(timeout, 3)} / ${results.length}              │`);
  if (other > 0) {
    console.log(`  │  ❓ Other:               ${padLeft(other, 3)} / ${results.length}              │`);
  }
  console.log('  └─────────────────────────────────────────────┘');

  // ── ACTIONABLE INSIGHTS ──
  const notDeployed = results.filter(r => r.statusCode === 404);
  const crashed = results.filter(r => r.statusCode >= 500);

  if (notDeployed.length > 0) {
    console.log('\n  🚨 ROUTES NOT DEPLOYED ON LIVE SERVER:');
    for (const r of notDeployed) {
      console.log(`     • ${r.method} ${r.path}  →  ${r.description}`);
    }
  }

  if (crashed.length > 0) {
    console.log('\n  🔥 ROUTES CRASHING (500+ errors):');
    for (const r of crashed) {
      console.log(`     • ${r.method} ${r.path}  →  ${r.description}`);
    }
  }

  if (needsAuth > 0 && !AUTH_TOKEN) {
    console.log('\n  💡 TIP: Set LOGIN_EMAIL and LOGIN_PASSWORD at the top of this script for auto-login.');
    console.log('     Or paste a token directly into AUTH_TOKEN.');
  }

  console.log('\n═══════════════════════════════════════════════════════════════════════════════════════════════════════════');
  console.log(`  ✅ Audit complete. Scanned ${results.length} endpoints in ${new Date().toLocaleTimeString()}`);
  console.log('═══════════════════════════════════════════════════════════════════════════════════════════════════════════\n');
}

main().catch(console.error);
