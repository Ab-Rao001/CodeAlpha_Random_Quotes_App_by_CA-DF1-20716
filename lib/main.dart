import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Random Quote Generator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const RandomQuoteScreen(),
    );
  }
}

class Quote {
  Quote({required this.text, required this.author});

  final String text;
  final String author;

  factory Quote.fromJson(Map<String, dynamic> json) {
    return Quote(
      text: json['quote'] as String,
      author: (json['author'] as String).trim(),
    );
  }
}

class RandomQuoteScreen extends StatefulWidget {
  const RandomQuoteScreen({super.key});

  @override
  State<RandomQuoteScreen> createState() => _RandomQuoteScreenState();
}

class _RandomQuoteScreenState extends State<RandomQuoteScreen> {
  final Random _random = Random();
  List<Quote> _quotes = [];
  Quote? _currentQuote;
  bool _isLoading = true;
  String? _error;
  
  // List of background images
  final List<String> _backgroundImages = [
    'assets/images/nature-doroga-izgib-razmetki-zakat-nebo-126130.jpg',
    'assets/images/nature-most-reka-techenie-sakura-146275.jpg',
    'assets/images/nature-palmi-gori-solnechnii_svet-nebo-138433.jpg',
    'assets/images/pexels-emanuele-ronzani-2155625755-33947745.jpg',
    'assets/images/pexels-krista-glizdeniece-2150567376-35466385.jpg',
    'assets/images/pexels-lexi-lauwers-1431940-35460153.jpg',
    'assets/images/starry-sky-8199764_1280.jpg',
  ];
  String? _currentBackgroundImage;
  int? _lastImageIndex;

  @override
  void initState() {
    super.initState();
    _loadQuotes();
  }

  Future<void> _loadQuotes() async {
    try {
      final jsonString = await rootBundle.loadString('assets/quotes.json');
      final List<dynamic> decoded = jsonDecode(jsonString) as List<dynamic>;
      _quotes = decoded
          .map((item) => Quote.fromJson(item as Map<String, dynamic>))
          .toList();
      _showRandomQuote();
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = 'Failed to load quotes';
      });
    }
  }

  void _showRandomQuote() {
    if (_quotes.isEmpty) {
      setState(() {
        _isLoading = false;
        _error = 'No quotes available';
      });
      return;
    }

    // Select a random quote
    final randomQuoteIndex = _random.nextInt(_quotes.length);
    
    // Select a random background image (different from the last one)
    int randomImageIndex;
    if (_backgroundImages.length > 1) {
      do {
        randomImageIndex = _random.nextInt(_backgroundImages.length);
      } while (randomImageIndex == _lastImageIndex);
    } else {
      randomImageIndex = 0;
    }
    _lastImageIndex = randomImageIndex;

    setState(() {
      _isLoading = false;
      _error = null;
      _currentQuote = _quotes[randomQuoteIndex];
      _currentBackgroundImage = _backgroundImages[randomImageIndex];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: _currentBackgroundImage != null
              ? DecorationImage(
                  image: AssetImage(_currentBackgroundImage!),
                  fit: BoxFit.cover,
                )
              : null,
          gradient: _currentBackgroundImage == null
              ? const LinearGradient(
                  colors: [
                    Color(0xFF1E3C72),
                    Color(0xFF2A5298),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                )
              : null,
        ),
        child: Container(
          // Semi-transparent overlay to ensure text readability
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.4),
          ),
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Center(
                        child: _buildQuoteContent(),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF1E3C72),
                          padding: const EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 24,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed:
                            _isLoading || _quotes.isEmpty ? null : _showRandomQuote,
                        child: const Text(
                          'New Quote',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuoteContent() {
    if (_isLoading) {
      return const CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
      );
    }

    if (_error != null) {
      return Text(
        _error!,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
        ),
      );
    }

    if (_currentQuote == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.35),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(
            Icons.format_quote,
            color: Colors.white70,
            size: 32,
          ),
          const SizedBox(height: 12),
          Text(
            '“${_currentQuote!.text}”',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '- ${_currentQuote!.author}',
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 16,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}


