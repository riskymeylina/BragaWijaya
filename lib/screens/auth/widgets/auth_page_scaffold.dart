import 'package:flutter/material.dart';

class AuthPageScaffold extends StatelessWidget {
  const AuthPageScaffold({
    super.key,
    required this.headerImagePath,
    required this.title,
    required this.subtitle,
    required this.child,
    this.footer,
    this.showBackButton = false,
    this.onBack,
    this.topImageFraction = 0.42,
    this.panelTopFraction = 0.38,
    this.panelRadius = 40,
    this.header,
    this.titleAlignment = CrossAxisAlignment.start,
    this.titleTextAlign,
    this.bodyScroll = true,
    this.overlayButtonColor,
  });

  final String headerImagePath;
  final String title;
  final String subtitle;
  final Widget child;
  final Widget? footer;
  final bool showBackButton;
  final VoidCallback? onBack;
  final double topImageFraction;
  final double panelTopFraction;
  final double panelRadius;
  final Widget? header;
  final CrossAxisAlignment titleAlignment;
  final TextAlign? titleTextAlign;
  final bool bodyScroll;
  final Color? overlayButtonColor;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final titleStyle = Theme.of(context).textTheme.headlineSmall?.copyWith(
      fontWeight: FontWeight.bold,
      color: Colors.black87,
      fontSize: 26,
    );
    final subtitleStyle = Theme.of(
      context,
    ).textTheme.bodyMedium?.copyWith(color: Colors.black54, fontSize: 15);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Stack(
            children: [
              SizedBox(
                height: height * topImageFraction,
                width: double.infinity,
                child: Image.asset(
                  headerImagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      Container(color: Colors.grey[200]),
                ),
              ),
              Column(
                children: [
                  SizedBox(height: height * panelTopFraction),
                  ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(panelRadius),
                    ),
                    child: Container(
                      width: double.infinity,
                      color: Colors.white,
                      padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (header != null) ...[
                            header!,
                            const SizedBox(height: 24),
                          ],
                          SizedBox(
                            width: double.infinity,
                            child: Column(
                              crossAxisAlignment: titleAlignment,
                              children: [
                                Text(
                                  title,
                                  textAlign: titleTextAlign,
                                  style: titleStyle,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  subtitle,
                                  textAlign: titleTextAlign,
                                  style: subtitleStyle,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 32),
                          bodyScroll
                              ? child
                              : SizedBox(width: double.infinity, child: child),
                          if (footer != null) ...[
                            const SizedBox(height: 10),
                            footer!,
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (showBackButton)
                Positioned(
                  top: 16,
                  left: 16,
                  child: CircleAvatar(
                    backgroundColor:
                        overlayButtonColor ??
                        Colors.white.withValues(alpha: 0.9),
                    child: IconButton(
                      icon: Icon(
                        Icons.arrow_back,
                        color: overlayButtonColor == null
                            ? Colors.black
                            : Colors.white,
                      ),
                      onPressed: onBack ?? () => Navigator.pop(context),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
