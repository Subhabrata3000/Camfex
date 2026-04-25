import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/network_image_with_fallback.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/star_rating.dart';
import '../../core/widgets/shimmer_loading.dart';
import '../../core/widgets/empty_state_widget.dart';
import '../../data/models/photographer.dart';
import '../../data/models/review.dart';
import '../../data/services/photographer_service.dart';
import '../booking/booking_screen.dart';
import '../chat/chat_screen.dart';

// ─────────────────────────────────────────────
// PURPLE & WHITE PREMIUM THEME CONSTANTS
// ─────────────────────────────────────────────
class _Theme {
  static const Color bg           = Color(0xFFF7F5FF);       // Soft lavender white
  static const Color surface      = Color(0xFFFFFFFF);       // Pure white cards
  static const Color surfaceCard  = Color(0xFFFBF9FF);       // Near-white tinted
  static const Color primary      = Color(0xFF6C3CE1);       // Deep violet
  static const Color primaryLight = Color(0xFF9B72F5);       // Soft amethyst
  static const Color primaryPale  = Color(0xFFEDE8FF);       // Pale lavender
  static const Color accent       = Color(0xFFB06FFF);       // Vivid purple accent
  static const Color inkDark      = Color(0xFF1A0A3B);       // Near-black indigo
  static const Color inkMid       = Color(0xFF5C4D7A);       // Muted grape
  static const Color inkLight     = Color(0xFF9D8EC4);       // Soft lavender grey
  static const Color divider      = Color(0xFFE8E1F8);       // Lavender divider
  static const Color gold         = Color(0xFFFFBB00);       // Award gold

  static const LinearGradient heroBg = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3B1FA3), Color(0xFF7B3FE4), Color(0xFFAA5BFF)],
    stops: [0.0, 0.55, 1.0],
  );

  static const LinearGradient cta = LinearGradient(
    colors: [Color(0xFF6C3CE1), Color(0xFF9B4FFF)],
  );

  static List<BoxShadow> cardShadow = [
    BoxShadow(color: const Color(0xFF6C3CE1).withOpacity(0.08), blurRadius: 32, offset: const Offset(0, 12)),
  ];

  static List<BoxShadow> ctaShadow = [
    BoxShadow(color: const Color(0xFF6C3CE1).withOpacity(0.35), blurRadius: 16, offset: const Offset(0, 6)),
  ];
}

// ─────────────────────────────────────────────
// MAIN SCREEN
// ─────────────────────────────────────────────
class PhotographerProfileScreen extends StatefulWidget {
  final Photographer photographer;
  final String heroTag;
  const PhotographerProfileScreen({super.key, required this.photographer, this.heroTag = 'photographer-avatar'});
  @override
  State<PhotographerProfileScreen> createState() => _PhotographerProfileScreenState();
}

class _PhotographerProfileScreenState extends State<PhotographerProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  bool _isFav = false;
  final _photographerService = Get.find<PhotographerService>();
  var _instagramFeed = <dynamic>[].obs;
  var _isLoadingInstagram = false.obs;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    _fetchInstagram();
  }

  Future<void> _fetchInstagram() async {
    try {
      _isLoadingInstagram.value = true;
      final feed = await _photographerService.getInstagramFeed(widget.photographer.id);
      _instagramFeed.assignAll(feed);
    } catch (e) {
      print('Error fetching instagram: $e');
    } finally {
      _isLoadingInstagram.value = false;
    }
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.photographer;
    return Scaffold(
      backgroundColor: _Theme.bg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          // ── HERO SLIVER APP BAR ──────────────────
          SliverAppBar(
            expandedHeight: 420,
            pinned: true,
            stretch: true,
            backgroundColor: _Theme.inkDark,
            elevation: 0,
            leading: _CircleIconBtn(
              icon: Icons.arrow_back_ios_new_rounded,
              onTap: () => Navigator.pop(context),
            ),
            actions: [
              _CircleIconBtn(
                icon: _isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                iconColor: _isFav ? const Color(0xFFFF5680) : Colors.white,
                onTap: () => setState(() => _isFav = !_isFav),
              ),
              const SizedBox(width: 8),
              _CircleIconBtn(
                icon: Icons.ios_share_rounded,
                onTap: () {},
              ),
              const SizedBox(width: 16),
            ],
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground, StretchMode.blurBackground],
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: '${widget.heroTag}-${p.id}',
                    child: NetworkImageWithFallback(
                        url: p.portfolio.isNotEmpty ? p.portfolio[0] : 'https://images.unsplash.com/photo-1492691527719-9d1e07e534b4?w=800', 
                        fit: BoxFit.cover),
                  ),
                  // Violet cinematic overlay
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0xFF2A0D6B).withOpacity(0.55),
                          Colors.transparent,
                          const Color(0xFF1A0A3B).withOpacity(0.82),
                        ],
                        stops: const [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                  // Subtle purple shimmer band at top
                  Positioned(
                    top: 0, left: 0, right: 0,
                    child: Container(
                      height: 120,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            const Color(0xFF4A1FCC).withOpacity(0.4),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Bottom "photographer name" preview teaser
                  Positioned(
                    bottom: 52, left: 24, right: 24,
                    child: Row(
                      children: [
                        // PRO badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6C3CE1), Color(0xFFAA5BFF)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [BoxShadow(color: _Theme.primary.withOpacity(0.5), blurRadius: 10, offset: const Offset(0, 4))],
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.diamond_rounded, color: Colors.white, size: 12),
                              SizedBox(width: 4),
                              Text('PRO', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11, letterSpacing: 1.2)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── BODY ────────────────────────────────
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -36),
              child: Container(
                decoration: const BoxDecoration(
                  color: _Theme.bg,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // ── IDENTITY HEADER ──────────────────
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // Avatar with purple ring
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF6C3CE1), Color(0xFFB06FFF)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(color: _Theme.primary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8)),
                              ],
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(color: _Theme.bg, shape: BoxShape.circle),
                              child: ClipOval(
                                child: NetworkImageWithFallback(url: p.avatar, width: 88, height: 88, fit: BoxFit.cover),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (p.isVerified)
                                    Row(
                                      children: [
                                        const Icon(Icons.verified_rounded, color: _Theme.primary, size: 16),
                                        const SizedBox(width: 5),
                                        Text('Verified Professional',
                                            style: TextStyle(color: _Theme.primary, fontWeight: FontWeight.w700, fontSize: 11, letterSpacing: 0.3)),
                                      ],
                                    ),
                                  const SizedBox(height: 6),
                                  Text(p.name,
                                      style: const TextStyle(
                                        fontSize: 26, fontWeight: FontWeight.w800,
                                        color: _Theme.inkDark, height: 1.15,
                                        letterSpacing: -0.5,
                                      )),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      // Specialty + Location chips
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                            decoration: BoxDecoration(
                              color: _Theme.primaryPale,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(p.specialty,
                                style: const TextStyle(color: _Theme.primary, fontWeight: FontWeight.w700, fontSize: 12)),
                          ),
                          const SizedBox(width: 10),
                          const Icon(Icons.place_rounded, color: _Theme.inkLight, size: 15),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(p.location,
                                style: const TextStyle(color: _Theme.inkLight, fontSize: 13, fontWeight: FontWeight.w500),
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                          ),
                        ],
                      ),

                      const SizedBox(height: 28),

                      // ── STATS ROW ────────────────────────
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 8),
                        decoration: BoxDecoration(
                          color: _Theme.surface,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: _Theme.cardShadow,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _StatPill(value: '${p.rating}', label: 'Rating', icon: Icons.star_rounded, highlight: true),
                            _VertDivider(),
                            _StatPill(value: '${p.reviewCount}', label: 'Reviews', icon: Icons.chat_bubble_outline_rounded),
                            _VertDivider(),
                            _StatPill(value: '${p.bookingCount}+', label: 'Bookings', icon: Icons.camera_alt_rounded),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      // ── ABOUT ────────────────────────────
                      const Text('About Me',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _Theme.inkDark, letterSpacing: -0.3)),
                      const SizedBox(height: 10),
                      Text(p.bio,
                          style: const TextStyle(color: _Theme.inkMid, height: 1.65, fontSize: 14, fontWeight: FontWeight.w400)),

                      const SizedBox(height: 20),

                      // Tags
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        child: Row(
                          children: p.tags.map((t) => Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: _Theme.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: _Theme.divider, width: 1.5),
                            ),
                            child: Text(t, style: const TextStyle(color: _Theme.inkMid, fontSize: 12, fontWeight: FontWeight.w600)),
                          )).toList(),
                        ),
                      ),

                      const SizedBox(height: 36),

                      // ── PREMIUM TAB BAR ──────────────────
                      Container(
                        height: 52,
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: _Theme.primaryPale,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: TabBar(
                          controller: _tabCtrl,
                          indicator: BoxDecoration(
                            gradient: const LinearGradient(colors: [Color(0xFF6C3CE1), Color(0xFF9B4FFF)]),
                            borderRadius: BorderRadius.circular(13),
                            boxShadow: [BoxShadow(color: _Theme.primary.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 3))],
                          ),
                          indicatorSize: TabBarIndicatorSize.tab,
                          labelColor: Colors.white,
                          unselectedLabelColor: _Theme.inkMid,
                          labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                          dividerColor: Colors.transparent,
                          tabs: const [Tab(text: 'Instagram'), Tab(text: 'Reviews'), Tab(text: 'Packages')],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ── TAB VIEWS ───────────────────────────
          SliverFillRemaining(
            hasScrollBody: true,
            child: TabBarView(
              controller: _tabCtrl,
              physics: const BouncingScrollPhysics(),
              children: [
                _InstagramFeed(feed: _instagramFeed, isLoading: _isLoadingInstagram),
                const _ReviewsList(reviews: []),
                _PackagesList(pricePerHour: p.pricePerHour),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _BottomCTA(photographer: p),
    );
  }
}

// ─────────────────────────────────────────────
// COMPONENTS
// ─────────────────────────────────────────────

class _CircleIconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? iconColor;
  const _CircleIconBtn({required this.icon, required this.onTap, this.iconColor});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(8),
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(shape: BoxShape.circle),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(0.35), width: 1.2),
            ),
            child: Icon(icon, color: iconColor ?? Colors.white, size: 20),
          ),
        ),
      ),
    );
  }
}

class _VertDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 44, color: _Theme.divider);
}

class _StatPill extends StatelessWidget {
  final String value, label;
  final IconData icon;
  final bool highlight;
  const _StatPill({required this.value, required this.label, required this.icon, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: highlight ? _Theme.primaryPale : const Color(0xFFF3F0FF),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: highlight ? _Theme.gold : _Theme.primaryLight, size: 18),
        ),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _Theme.inkDark, letterSpacing: -0.5)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 11, color: _Theme.inkLight, fontWeight: FontWeight.w500)),
      ],
    );
  }
}

// ── BOTTOM CTA BAR ───────────────────────────
class _BottomCTA extends StatelessWidget {
  final Photographer photographer;
  const _BottomCTA({required this.photographer});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      height: 80,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.92),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: _Theme.divider, width: 1.5),
              boxShadow: [
                BoxShadow(color: _Theme.primary.withOpacity(0.12), blurRadius: 30, offset: const Offset(0, 8)),
              ],
            ),
            child: Row(
              children: [
                // Price
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Starting from',
                        style: TextStyle(fontSize: 10, color: _Theme.inkLight, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 2),
                    Text(
                      '₹${(photographer.pricePerHour / 100).round() * 100}/hr',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: _Theme.inkDark, letterSpacing: -0.5),
                    ),
                  ],
                ),
                const SizedBox(width: 10),
                // Chat button
                GestureDetector(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => ChatScreen(
                        conversationId: 'new',
                        participantName: photographer.name,
                        participantAvatar: photographer.avatar,
                        receiverId: photographer.id,
                      ))),
                  child: Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: _Theme.primaryPale,
                      shape: BoxShape.circle,
                      border: Border.all(color: _Theme.divider, width: 1.5),
                    ),
                    child: const Icon(Icons.forum_rounded, color: _Theme.primary, size: 22),
                  ),
                ),
                const SizedBox(width: 8),
                // Book Now button
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => BookingScreen(photographer: photographer))),
                    child: Container(
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: _Theme.cta,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: _Theme.ctaShadow,
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.calendar_month_rounded, color: Colors.white, size: 16),
                          SizedBox(width: 8),
                          Text('BOOK NOW',
                              style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── INSTAGRAM FEED ───────────────────────────
class _InstagramFeed extends StatelessWidget {
  final RxList<dynamic> feed;
  final RxBool isLoading;
  final VoidCallback? onRetry;
  const _InstagramFeed({required this.feed, required this.isLoading, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (isLoading.value) {
        // Shimmer skeleton grid instead of a spinner
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 100),
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3, crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 1),
          itemCount: 9,
          itemBuilder: (_, __) => const ShimmerLoading(height: 100, borderRadius: 12),
        );
      }
      
      if (feed.isEmpty) {
        return EmptyStateWidget.noInstagram();
      }

      return GridView.builder(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 100),
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 1),
        itemCount: feed.length,
        itemBuilder: (_, i) {
          final item = feed[i];
          final mediaUrl = item['media_url'] ?? '';
          
          return GestureDetector(
            onTap: () {
              // Open in browser or native IG app if possible
            },
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: _Theme.primary.withOpacity(0.05), blurRadius: 8)],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: NetworkImageWithFallback(url: mediaUrl, fit: BoxFit.cover),
              ),
            ),
          );
        },
      );
    });
  }
}

// ── REVIEWS LIST ─────────────────────────────
class _ReviewsList extends StatelessWidget {
  final List<Review> reviews;
  const _ReviewsList({required this.reviews});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 100),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: reviews.length,
      itemBuilder: (_, i) {
        final r = reviews[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _Theme.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _Theme.divider, width: 1.2),
            boxShadow: _Theme.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(colors: [Color(0xFF6C3CE1), Color(0xFFB06FFF)]),
                      shape: BoxShape.circle,
                    ),
                    child: ClipOval(child: NetworkImageWithFallback(url: r.userAvatar, width: 44, height: 44, fit: BoxFit.cover)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.userName,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: _Theme.inkDark)),
                        const SizedBox(height: 2),
                        Text('${r.date.day} ${_month(r.date.month)} ${r.date.year}',
                            style: const TextStyle(fontSize: 11, color: _Theme.inkLight, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                  // Star rating badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: _Theme.primaryPale,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star_rounded, color: _Theme.gold, size: 14),
                        const SizedBox(width: 4),
                        Text('${r.rating}',
                            style: const TextStyle(fontWeight: FontWeight.w800, color: _Theme.inkDark, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _Theme.primaryPale.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _Theme.divider, width: 1),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.format_quote_rounded, color: _Theme.primaryLight, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(r.comment,
                          style: const TextStyle(
                              color: _Theme.inkMid, fontSize: 14, height: 1.55,
                              fontStyle: FontStyle.italic, fontWeight: FontWeight.w500)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _month(int m) => ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][m-1];
}

// ── PACKAGES LIST ─────────────────────────────
class _PackagesList extends StatelessWidget {
  final double pricePerHour;
  const _PackagesList({required this.pricePerHour});

  @override
  Widget build(BuildContext context) {
    final packages = [
      {
        'name': 'Basic Shoot', 'time': '2 Hours', 'price': pricePerHour * 2,
        'desc': 'Perfect for quick professional portraits or brief event coverage.',
        'features': ['100+ High-res photos', 'Basic color correction', 'Online gallery link', '1 Location'],
      },
      {
        'name': 'Standard Premium', 'time': '5 Hours', 'price': pricePerHour * 4.5,
        'desc': 'Our most popular choice for half-day events and extended modeling.',
        'features': ['300+ Retouched photos', 'Advanced editing & grading', 'Same-day preview (10 pics)', 'Up to 2 Locations', 'USB drive delivery'],
      },
      {
        'name': 'Full Event Pass', 'time': 'Full Day', 'price': pricePerHour * 8,
        'desc': 'Comprehensive coverage for weddings or major all-day events.',
        'features': ['500+ Mastered photos', 'Assistant photographer', 'Premium photo album', 'Up to 4 Locations', 'Drone shots included'],
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 100),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: packages.length,
      itemBuilder: (_, i) {
        final pkg = packages[i];
        final isPopular = i == 1;

        return Container(
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            color: isPopular ? null : _Theme.surface,
            gradient: isPopular
                ? const LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [Color(0xFF4B20C8), Color(0xFF7B3FE4), Color(0xFFAA5BFF)],
                stops: [0.0, 0.5, 1.0])
                : null,
            borderRadius: BorderRadius.circular(28),
            border: isPopular ? null : Border.all(color: _Theme.divider, width: 1.5),
            boxShadow: isPopular
                ? [BoxShadow(color: _Theme.primary.withOpacity(0.35), blurRadius: 30, offset: const Offset(0, 12))]
                : _Theme.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isPopular)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: const BoxDecoration(
                    color: Colors.white12,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
                    border: Border(bottom: BorderSide(color: Colors.white24, width: 1)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.local_fire_department_rounded, color: Colors.white, size: 14),
                      SizedBox(width: 6),
                      Text('MOST POPULAR', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.6)),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(pkg['name'] as String,
                                  style: TextStyle(
                                    fontSize: 20, fontWeight: FontWeight.w800,
                                    color: isPopular ? Colors.white : _Theme.inkDark,
                                    letterSpacing: -0.4,
                                  )),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(Icons.schedule_rounded,
                                      size: 13, color: isPopular ? Colors.white60 : _Theme.inkLight),
                                  const SizedBox(width: 5),
                                  Text(pkg['time'] as String,
                                      style: TextStyle(
                                          fontWeight: FontWeight.w600, fontSize: 13,
                                          color: isPopular ? Colors.white70 : _Theme.inkMid)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '₹${((pkg['price'] as double) / 100).round() * 100}',
                          style: TextStyle(
                            fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.5,
                            color: isPopular ? Colors.white : _Theme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(pkg['desc'] as String,
                        style: TextStyle(
                            color: isPopular ? Colors.white70 : _Theme.inkLight, height: 1.5, fontSize: 13)),
                    const SizedBox(height: 20),
                    Divider(color: isPopular ? Colors.white24 : _Theme.divider, height: 1),
                    const SizedBox(height: 20),
                    // Features
                    ...(pkg['features'] as List<String>).map((f) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: isPopular ? Colors.white24 : _Theme.primaryPale,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.check_rounded,
                                color: isPopular ? Colors.white : _Theme.primary, size: 12),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(f,
                                style: TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w500,
                                    color: isPopular ? Colors.white : _Theme.inkMid)),
                          ),
                        ],
                      ),
                    )),
                    const SizedBox(height: 18),
                    // CTA
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      decoration: BoxDecoration(
                        color: isPopular ? Colors.white : null,
                        gradient: isPopular ? null : _Theme.cta,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: isPopular
                            ? [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 10, offset: const Offset(0, 4))]
                            : _Theme.ctaShadow,
                      ),
                      child: Text(
                        'Select Package',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isPopular ? _Theme.primary : Colors.white,
                          fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}