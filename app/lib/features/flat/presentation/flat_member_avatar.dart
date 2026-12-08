import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/generated/export.dart';
import '../../../core/ui/member_colors.dart';
import '../application/session_controller.dart';

/// A member's [MemberAvatar], coloured by their place in the flat.
class FlatMemberAvatar extends ConsumerWidget {
  const FlatMemberAvatar({
    required this.id,
    required this.name,
    this.size = 40,
    super.key,
  });

  final String? id;
  final String name;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = ref.watch(
      sessionControllerProvider.select((s) => s.value?.members),
    );
    final ids = [for (final m in members ?? const <Member>[]) m.id];
    return MemberAvatar(name: name, slot: memberSlot(ids, id), size: size);
  }
}
