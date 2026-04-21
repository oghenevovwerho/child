import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

// ─── reusable bone shapes ───────────────────────────────────────────────────
class _Bone extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const _Bone({required this.width, this.height = 14, this.radius = 8});

  @override
  Widget build(BuildContext context) => Bone(
    width: width,
    height: height,
    borderRadius: BorderRadius.circular(radius),
  );
}

// ────────────────────────────────────────────────────────────────────────────
// Dashboard skeleton
// ────────────────────────────────────────────────────────────────────────────
class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      //config: _config(isDark),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          // Greeting hero
          _card(
            height: 130,
            radius: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Bone.circle(size: 48),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Bone(width: 90, height: 11),
                          const SizedBox(height: 6),
                          _Bone(width: 140, height: 20),
                        ],
                      ),
                    ),
                    _Bone(width: 80, height: 26, radius: 20),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: List.generate(
                    4,
                    (_) => Expanded(
                      child: Column(
                        children: [
                          _Bone(width: 14, height: 14, radius: 4),
                          const SizedBox(height: 4),
                          _Bone(width: 32, height: 13),
                          const SizedBox(height: 2),
                          _Bone(width: 40, height: 9),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Stats row
          Row(
            children: List.generate(
              3,
              (_) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _card(
                    height: 105,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Bone.circle(size: 34),
                        const SizedBox(height: 10),
                        _Bone(width: 48, height: 22),
                        const SizedBox(height: 4),
                        _Bone(width: 60, height: 10),
                        const SizedBox(height: 6),
                        _Bone(width: double.infinity, height: 4),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Quick access
          _card(
            height: 100,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Bone(width: 90, height: 11),
                const SizedBox(height: 12),
                Row(
                  children: List.generate(
                    4,
                    (_) => Expanded(
                      child: Column(
                        children: [
                          Bone.circle(size: 44),
                          const SizedBox(height: 6),
                          _Bone(width: 38, height: 10),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          // Section header
          _sectionHeader(),
          const SizedBox(height: 8),
          ..._scheduleTiles(2),
          const SizedBox(height: 18),
          _sectionHeader(),
          const SizedBox(height: 8),
          ..._assignmentTiles(2),
        ],
      ),
    );
  }

  Widget _card({required double height, double radius = 16, Widget? child}) {
    return Container(
      height: child == null ? height : null,
      padding: child != null ? const EdgeInsets.all(14) : null,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    );
  }

  Widget _sectionHeader() => Row(
    children: [
      _Bone(width: 17, height: 17, radius: 4),
      const SizedBox(width: 7),
      _Bone(width: 130, height: 16),
      const Spacer(),
      _Bone(width: 50, height: 12, radius: 4),
    ],
  );

  List<Widget> _scheduleTiles(int count) => List.generate(
    count,
    (_) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: _card(
        height: 68,
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Bone(width: 50, height: 11),
                const SizedBox(height: 4),
                _Bone(width: 40, height: 10),
              ],
            ),
            Container(
              width: 3,
              height: 40,
              margin: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Bone(width: double.infinity, height: 14),
                  const SizedBox(height: 5),
                  _Bone(width: 160, height: 11),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  List<Widget> _assignmentTiles(int count) => List.generate(
    count,
    (_) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: _card(
        height: 68,
        child: Row(
          children: [
            Container(
              width: 3.5,
              height: 46,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 12),
            Bone.circle(size: 38),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Bone(width: double.infinity, height: 14),
                  const SizedBox(height: 5),
                  _Bone(width: 120, height: 11),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// ────────────────────────────────────────────────────────────────────────────
// Subjects skeleton  (banner + 4-card grid)
// ────────────────────────────────────────────────────────────────────────────
class SubjectsSkeleton extends StatelessWidget {
  const SubjectsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,

      //config: _config(isDark),
      child: ListView(
        padding: const EdgeInsets.all(16),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          // Banner
          Container(
            height: 70,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(
                3,
                (_) => Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _Bone(width: 50, height: 20),
                    const SizedBox(height: 4),
                    _Bone(width: 70, height: 10),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.82,
            children: List.generate(
              6,
              (_) => Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Bone(
                          width: 40,
                          height: 40,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        _Bone(width: 32, height: 24, radius: 12),
                      ],
                    ),
                    const Spacer(),
                    _Bone(width: double.infinity, height: 14),
                    const SizedBox(height: 4),
                    _Bone(width: 100, height: 11),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _Bone(width: 24, height: 11),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _Bone(
                            width: double.infinity,
                            height: 5,
                            radius: 4,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Assignments skeleton
// ────────────────────────────────────────────────────────────────────────────
class AssignmentsSkeleton extends StatelessWidget {
  const AssignmentsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      //config: _config(isDark),
      child: Column(
        children: [
          // Filter chips row
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: 5,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (_, i) => _Bone(
                width: [40.0, 66.0, 76.0, 58.0, 74.0][i],
                height: 32,
                radius: 20,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(children: [_Bone(width: 100, height: 12)]),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
              itemCount: 5,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, _) => Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Bone(
                      width: 42,
                      height: 42,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _Bone(
                                  width: double.infinity,
                                  height: 14,
                                ),
                              ),
                              const SizedBox(width: 8),
                              _Bone(width: 58, height: 22, radius: 20),
                            ],
                          ),
                          const SizedBox(height: 6),
                          _Bone(width: double.infinity, height: 11),
                          const SizedBox(height: 3),
                          _Bone(width: 200, height: 11),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              _Bone(width: 70, height: 22, radius: 8),
                              const SizedBox(width: 8),
                              _Bone(width: 60, height: 11),
                              const SizedBox(width: 8),
                              _Bone(width: 50, height: 11),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Grades skeleton
// ────────────────────────────────────────────────────────────────────────────
class GradesSkeleton extends StatelessWidget {
  const GradesSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      //config: _config(isDark),
      child: ListView(
        padding: const EdgeInsets.all(16),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          // Hero card
          Container(
            height: 110,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Bone(width: 120, height: 11),
                      const SizedBox(height: 6),
                      _Bone(width: 90, height: 30),
                      const SizedBox(height: 10),
                      _Bone(width: double.infinity, height: 6, radius: 6),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Bone.circle(size: 70),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Subject breakdown
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Bone(width: 140, height: 14),
                const SizedBox(height: 14),
                ...List.generate(
                  5,
                  (_) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Bone(
                          width: 28,
                          height: 28,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _Bone(width: 100, height: 12),
                                  _Bone(width: 50, height: 12),
                                ],
                              ),
                              const SizedBox(height: 5),
                              _Bone(
                                width: double.infinity,
                                height: 5,
                                radius: 4,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Bar chart area
          Container(
            height: 220,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Bone(width: 140, height: 14),
                const SizedBox(height: 16),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [90.0, 130.0, 110.0, 70.0, 100.0, 120.0]
                        .map(
                          (h) => Bone(
                            width: 20,
                            height: h,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(6),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _Bone(width: 160, height: 16),
          const SizedBox(height: 10),
          ...List.generate(
            4,
            (_) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Bone(
                      width: 40,
                      height: 40,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Bone(width: double.infinity, height: 13),
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              _Bone(width: 8, height: 8, radius: 4),
                              const SizedBox(width: 5),
                              _Bone(width: 80, height: 11),
                              const SizedBox(width: 8),
                              _Bone(width: 40, height: 9),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _Bone(width: 45, height: 13),
                        const SizedBox(height: 3),
                        _Bone(width: 35, height: 10),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Schedule skeleton
// ────────────────────────────────────────────────────────────────────────────
class ScheduleSkeleton extends StatelessWidget {
  const ScheduleSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      //config: _config(isDark),
      child: Column(
        children: [
          // Day selector strip
          Container(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.all(5),
            child: Row(
              children: List.generate(
                5,
                (i) => Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: i < 4 ? 4 : 0),
                    child: Bone(
                      width: double.infinity,
                      height: double.infinity,
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Row(
              children: [
                _Bone(width: 90, height: 16),
                const SizedBox(width: 8),
                _Bone(width: 64, height: 22, radius: 20),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
              itemCount: 4,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, _) => Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 58,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Bone(width: 50, height: 11),
                          const SizedBox(height: 4),
                          _Bone(width: 40, height: 10),
                        ],
                      ),
                    ),
                    Container(
                      width: 3,
                      height: 40,
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Bone(width: double.infinity, height: 14),
                          const SizedBox(height: 5),
                          _Bone(width: 160, height: 11),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Notifications skeleton
// ────────────────────────────────────────────────────────────────────────────
class NotificationsSkeleton extends StatelessWidget {
  const NotificationsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      //config: _config(isDark),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: 5,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (_, _) => Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Bone(
                width: 42,
                height: 42,
                borderRadius: BorderRadius.circular(12),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _Bone(width: double.infinity, height: 13),
                        ),
                        const SizedBox(width: 8),
                        _Bone(width: 40, height: 10),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _Bone(width: double.infinity, height: 11),
                    const SizedBox(height: 3),
                    _Bone(width: 180, height: 11),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Profile skeleton
// ────────────────────────────────────────────────────────────────────────────
class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      //config: _config(isDark),
      child: ListView(
        padding: const EdgeInsets.all(16),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          // Hero gradient card
          Container(
            height: 200,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Bone.circle(size: 72),
                const SizedBox(height: 12),
                _Bone(width: 160, height: 20),
                const SizedBox(height: 6),
                _Bone(width: 200, height: 12),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _Bone(width: 72, height: 26, radius: 20),
                    const SizedBox(width: 8),
                    _Bone(width: 80, height: 26, radius: 20),
                    const SizedBox(width: 8),
                    _Bone(width: 90, height: 26, radius: 20),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Stats row
          Row(
            children: List.generate(
              3,
              (i) => Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: i < 2 ? 10 : 0),
                  child: Container(
                    height: 110,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Bone(
                          width: 32,
                          height: 32,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        const SizedBox(height: 10),
                        _Bone(width: 44, height: 20),
                        const SizedBox(height: 4),
                        _Bone(width: 36, height: 10),
                        const SizedBox(height: 2),
                        _Bone(width: 50, height: 10),
                        const SizedBox(height: 5),
                        _Bone(width: double.infinity, height: 3, radius: 2),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Subject performance
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Bone(width: 150, height: 14),
                const SizedBox(height: 14),
                ...List.generate(
                  5,
                  (_) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Bone(
                          width: 32,
                          height: 32,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _Bone(width: 90, height: 12),
                                  _Bone(width: 60, height: 12),
                                ],
                              ),
                              const SizedBox(height: 5),
                              _Bone(
                                width: double.infinity,
                                height: 5,
                                radius: 4,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
