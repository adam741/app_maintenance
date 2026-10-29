import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'app_colors.dart';
import 'home_page.dart';

void main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Read the app's display name from the platform itself (the same
  // value set in AndroidManifest.xml / Info.plist) instead of hardcoding
  // it as a separate string in the Dart source.
  final packageInfo = await PackageInfo.fromPlatform();

  runApp(StoreApp(appName: packageInfo.appName));

  // Remove the plain native splash almost immediately; our own
  // SplashScreen widget (with the rounded-corner logo) takes over
  // and controls the full 2s display time itself.
  FlutterNativeSplash.remove();
}

class StoreApp extends StatelessWidget {
  const StoreApp({super.key, required this.appName});

  final String appName;

  @override
  Widget build(BuildContext context) {
    final baseTextTheme = GoogleFonts.poppinsTextTheme();
    return MaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      // Arabic is the only language the app ships with; this also makes
      // Flutter lay the whole app out right-to-left automatically.
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.accent,
        ),
        textTheme: baseTextTheme.apply(
          bodyColor: AppColors.textDark,
          displayColor: AppColors.textDark,
        ),
      ),
      home: SplashScreen(appName: appName),
    );
  }
}

/// Shows the app logo with rounded corners (clipped in code, not baked
/// into the PNG) on a white background, zooming it in with a slight
/// bounce, with the app name closely following right underneath it so
/// the two read as one unit. Shown for exactly 2 seconds, then hands off
/// to the store home page.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.appName});

  final String appName;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _logoController;
  late final Animation<double> _logoScale;
  late final Animation<double> _textFade;
  late final Animation<Offset> _textSlide;

  @override
  void initState() {
    super.initState();

    // Zoom the logo in with a slight overshoot ("grows a bit then settles
    // back") over the full 2s the splash screen is shown for.
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _logoScale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOutBack),
    );

    // The app name fades and slides in early, close behind the logo, so
    // the icon and the name read as one unit rather than two separate
    // beats.
    _textFade = CurvedAnimation(
      parent: _logoController,
      curve: const Interval(0.15, 0.65, curve: Curves.easeOut),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(_textFade);

    _logoController.forward();

    Future.delayed(const Duration(milliseconds: 2000), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => HomePage(appName: widget.appName),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(
              scale: _logoScale,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(40),
                child: Image.asset(
                  'assets/images/icon.png',
                  width: 160,
                  height: 160,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 12),
            FadeTransition(
              opacity: _textFade,
              child: SlideTransition(
                position: _textSlide,
                child: Text(
                  widget.appName,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: AppColors.textDark,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
