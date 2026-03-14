import 'package:flutter/material.dart';
import '../models/users.dart';
import 'default_avatar.dart';

class UserAvatar extends StatelessWidget {
  final User? user;
  final double radius;
  final bool showBorder;
  final Color? borderColor;
  final double borderWidth;
  final Widget? fallbackIcon;

  const UserAvatar({
    Key? key,
    required this.user,
    this.radius = 24,
    this.showBorder = false,
    this.borderColor,
    this.borderWidth = 2,
    this.fallbackIcon,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final hasImage = user?.imageUrl != null && user!.imageUrl!.isNotEmpty;
    
    Widget avatar;
    
    if (hasImage) {
      // Afficher l'image de profil
      avatar = CircleAvatar(
        radius: radius,
        backgroundColor: Colors.white,
        backgroundImage: NetworkImage(user!.imageUrl!),
      );
    } else {
      // Afficher l'avatar par défaut avec les initiales
      avatar = DefaultAvatar(
        radius: radius,
        name: user?.name != null ? '${user!.name} ${user!.lastName}' : null,
        backgroundColor: Colors.orange,
        textColor: Colors.white,
      );
    }

    if (showBorder) {
      avatar = Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: borderColor ?? Colors.white,
            width: borderWidth,
          ),
        ),
        child: avatar,
      );
    }

    return avatar;
  }
}

class UserAvatarWithGradient extends StatelessWidget {
  final User? user;
  final double radius;
  final Gradient? gradient;
  final EdgeInsets padding;
  final List<BoxShadow>? boxShadow;

  const UserAvatarWithGradient({
    Key? key,
    required this.user,
    this.radius = 24,
    this.gradient,
    this.padding = const EdgeInsets.all(4),
    this.boxShadow,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final hasImage = user?.imageUrl != null && user!.imageUrl!.isNotEmpty;
    
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: gradient,
        shape: BoxShape.circle,
        boxShadow: boxShadow,
      ),
      child: hasImage 
          ? CircleAvatar(
              radius: radius,
              backgroundColor: Colors.white,
              backgroundImage: NetworkImage(user!.imageUrl!),
            )
          : DefaultAvatar(
              radius: radius,
              name: user?.name != null ? '${user!.name} ${user!.lastName}' : null,
              backgroundColor: Colors.white,
              textColor: Colors.orange,
            ),
    );
  }
}
