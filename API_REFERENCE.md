# API Reference

Base URL: `/api/v1`

## 🔐 Authentication
| Method | Endpoint | Description | Access |
|---|---|---|---|
| POST | `/auth/register` | Register as a Client | Public |
| POST | `/auth/register-photographer` | Register as a Photographer (Incl. Trial) | Public |
| POST | `/auth/login` | Login and get JWT | Public |
| GET | `/auth/me` | Get current user info | Private |
| PUT | `/auth/update-profile` | Update profile (name, phone) | Private |
| PUT | `/auth/update-password` | Change password | Private |

## 📷 Photographers
| Method | Endpoint | Description | Access |
|---|---|---|---|
| GET | `/photographers` | Search photographers (paginated) | Public |
| GET | `/photographers/:id` | Get individual profile | Public |
| GET | `/photographers/me/profile` | Get currently logged in photographer profile | Private/Photographer |
| GET | `/photographers/me/dashboard` | Get combined photographer stats (bookings, earnings, etc) | Private/Photographer |
| PUT | `/photographers/profile` | Create/Update profile details | Private/Photographer |
| POST | `/photographers/instagram` | Fetch and link Instagram data | Private/Photographer |
| GET | `/photographers/:id/instagram` | View linked Instagram widget data | Public |

## 📦 Packages
| Method | Endpoint | Description | Access |
|---|---|---|---|
| GET | `/packages/photographer/:id` | List all packages for a photographer | Public |
| GET | `/packages/:id` | Get individual package details | Public |
| GET | `/packages/me` | List my own packages | Private/Photographer |
| POST | `/packages` | Create a new service package | Private/Photographer |
| PUT | `/packages/:id` | Update package details | Private/Owner/Admin |
| DELETE | `/packages/:id` | Soft delete package | Private/Owner/Admin |

## 📅 Bookings
| Method | Endpoint | Description | Access |
|---|---|---|---|
| POST | `/bookings` | Create new booking request | Private/Client |
| GET | `/bookings` | List my bookings (paginated) | Private |
| GET | `/bookings/:id` | Get booking details | Private |
| PUT | `/bookings/:id` | Update status (Confirm/Cancel/Reject) | Private/Photographer/Admin |

## 💳 Payments (Razorpay)
| Method | Endpoint | Description | Access |
|---|---|---|---|
| POST | `/payments/create-order` | Step 1: Create Razorpay Order | Private/Photog |
| POST | `/payments/verify` | Step 2: Verify signature after payment | Private/Photog |
| POST | `/payments/webhook` | Asynchronous payment notification | Public |

## 💎 Subscriptions
| Method | Endpoint | Description | Access |
|---|---|---|---|
| GET | `/subscriptions/plans` | List available plans | Public |
| GET | `/subscriptions/me` | Current subscription status | Private/Photographer |
| POST | `/subscriptions/purchase` | Subscribe to a plan | Private/Photographer |
| GET | `/subscriptions/history` | View payment history | Private/Photographer |

## 💬 Chat
| Method | Endpoint | Description | Access |
|---|---|---|---|
| GET | `/chat/conversations` | List all active chats | Private |
| GET | `/chat/:userId` | Get message history with user (paginated) | Private |
| POST | `/chat` | Send a new message | Private |
| PUT | `/chat/:userId/read` | Mark conversation as read | Private |

## ⭐ Reviews
| Method | Endpoint | Description | Access |
|---|---|---|---|
| GET | `/reviews` | Get all reviews (paginated) | Public |
| POST | `/bookings/:bookingId/reviews` | Leave review for completed booking | Private/Client |
| PUT | `/reviews/:id` | Edit my review | Private/Owner |
| DELETE | `/reviews/:id` | Remove my review | Private/Owner/Admin |

## 📁 Categories (Global & Personal)
| Method | Endpoint | Description | Access |
|---|---|---|---|
| GET | `/categories` | List active categories (global + ?photographerId) | Public |
| GET | `/categories/me/custom` | List my own custom categories | Private/Photographer |
| POST | `/categories` | Create new category (global if Admin) | Admin/Photog |
| PUT | `/categories/:id` | Update category details | Owner/Admin |
| DELETE | `/categories/:id` | Soft delete category | Owner/Admin |

## 💎 Subscription Plans
| Method | Endpoint | Description | Access |
|---|---|---|---|
| GET | `/plans` | List all active subscription plans | Public |
| GET | `/plans/:id` | Get individual plan details | Public |
| POST | `/admin/plans` | Create a new subscription plan | Admin |
| PUT | `/admin/plans/:id` | Update plan details | Admin |
| DELETE | `/admin/plans/:id` | Soft delete a plan | Admin |

## ⚙️ Platform Settings
| Method | Endpoint | Description | Access |
|---|---|---|---|
| GET | `/settings/public` | Get all public platform configurations | Public |
| GET | `/settings` | List all platform settings | Admin |
| GET | `/settings/:key` | Get specific setting | Admin |
| POST | `/settings` | Create a new global setting | Admin |
| PUT | `/settings/:key` | Update setting value | Admin |
| DELETE | `/settings/:key` | Delete setting | Admin |

## 🎭 Event Types
| Method | Endpoint | Description | Access |
|---|---|---|---|
| GET | `/event-types` | List all global event types | Public |
| POST | `/event-types` | Create new event type | Admin |
| PUT | `/event-types/:id` | Update event type | Admin |
| DELETE | `/event-types/:id` | Soft delete event type | Admin |

## 🛡️ Admin
| Method | Endpoint | Description | Access |
|---|---|---|---|
| GET | `/admin/stats` | Platform analytics & revenue | Admin |
| GET | `/admin/users` | List all system users | Admin |
| GET | `/admin/photographers` | List all photographer profiles | Admin |
| PUT | `/admin/users/:id/status` | Deactivate/Reactivate user | Admin |
| PUT | `/admin/photographers/:id/verify` | Verify photographer profile | Admin |
| PUT | `/admin/photographers/:id/trial` | Extend free trial period | Admin |
| PUT | `/admin/subscriptions/:id` | Manual subscription override | Admin |

---

### Global Features:
- **Pagination**: Most list endpoints support `page` and `limit` query parameters.
- **Sorting**: Support for `sort` (e.g. `?sort=-rating,pricing`).
- **Response Format**: All responses follow `{ success: true, data: ... }` pattern.
