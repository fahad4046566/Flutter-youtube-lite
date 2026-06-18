import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:youtube_lite/providers/auth_provider.dart';
import 'package:youtube_lite/services/video_service.dart';

class ChannelScreen extends StatefulWidget {
  final String username;
  const ChannelScreen({super.key, required this.username});

  @override
  State<ChannelScreen> createState() => _ChannelScreenState();
}

class _ChannelScreenState extends State<ChannelScreen> {
  late Future<Map<String, dynamic>> _channelFuture;
  bool _isSubscribed = false;
  String? _channelId;
  final VideoService _videoService = VideoService();

  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    final token = context.read<AuthProvider>().accessToken ?? '';
    _channelFuture = _videoService.getChannelProfile(token, widget.username);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Channel Info'),
        automaticallyImplyLeading: true,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _channelFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final channel = snapshot.data ?? {};

          // PostFrameCallback lagaya taake building ke waqt setState crash na kare

          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && !_initialized) {
              setState(() {
                _isSubscribed = channel['isSubscribed'] ?? false;
                _channelId = channel['_id'];
                _initialized = true;
              });
            }
          });

          // Pure UI ko Column ke andar wrap kar ke yahan se return kiya hai
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Image.network(
                      channel['coverImage'] ?? '',
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          Container(height: 180, color: Colors.grey[900]),
                    ),
                    Positioned(
                      bottom: -40,
                      left: 16,
                      child: CircleAvatar(
                        radius: 40,
                        backgroundImage: NetworkImage(channel['avatar'] ?? ''),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 50),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        channel['fullName'] ?? 'No Name',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 40,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            channel['username'] ?? '',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () async {
                              if (_channelId == null) return;
                              final token = context
                                  .read<AuthProvider>()
                                  .accessToken!;
                              await _videoService.toggleSubscription(
                                token,
                                _channelId!,
                              );
                              setState(() => _isSubscribed = !_isSubscribed);
                            },
                            child: Text(
                              _isSubscribed ? 'Subscribed' : 'Subscribe',
                            ),
                          ),
                        ],
                      ),
                      Text(
                        channel['email'] ?? '',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                const Divider(),
              ],
            ),
          );
        },
      ),
    );
  }
}
