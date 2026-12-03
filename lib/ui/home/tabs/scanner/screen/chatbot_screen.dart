import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/core/router/route_name.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';
import 'package:pharoh_lense/core/widgets/custome_text_form_field.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/repository/chat_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/cubit/chat_state.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/cubit/chat_cubit.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/widgets/bouncing_dots.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key, this.repository, this.viewModel});

  final ChatRepository? repository;
  final ChatCubit? viewModel;

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  late final ChatCubit _viewModel =
      widget.viewModel ?? ChatCubit(widget.repository ?? AiChatRepository());
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  bool _initializedContext = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedContext) {
      _initializedContext = true;
      _viewModel.initContext(ModalRoute.of(context)?.settings.arguments);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    if (widget.viewModel == null) {
      _viewModel.close();
    }
    super.dispose();
  }

  void _scrollToEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_scroll.hasClients) {
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
      );
    }
  });

  void _submit() {
    _viewModel.send(_controller.text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return BlocProvider<ChatCubit>.value(
      value: _viewModel,
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          backgroundColor: colors.surface,
          foregroundColor: colors.textPrimary,
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back, color: colors.primary),
          ),
          title: ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              colors: [colors.primary, colors.secondary],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ).createShader(bounds),
            child: Text(
              'Ai Tour Guide',
              style: context.textTheme.titleLarge?.copyWith(
                color: colors.overlayText,
              ),
            ),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              tooltip: 'Go to Home',
              onPressed: () => Navigator.pushNamedAndRemoveUntil(
                context,
                RouteName.home,
                (_) => false,
              ),
              icon: const Icon(Icons.home_outlined),
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: BlocConsumer<ChatCubit, ChatState>(
                listenWhen: (p, c) => p.messages != c.messages,
                listener: (_, _) => _scrollToEnd(),
                builder: (context, state) {
                  if (state.messages.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: Text(
                          state.artifactTitle != null
                              ? 'Ask anything about "${state.artifactTitle}".'
                              : 'Ask your AI Tour Guide about ancient Egyptian statues, dynasties, or sites.',
                          textAlign: TextAlign.center,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.all(16),
                    itemCount: state.messages.length,
                    itemBuilder: (_, i) {
                      final m = state.messages[i];
                      return Align(
                        alignment: m.isUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.sizeOf(context).width * 0.8,
                          ),
                          decoration: BoxDecoration(
                            color: m.isError
                                ? colors.error
                                : m.isUser
                                ? colors.primary
                                : colors.surfaceCard,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: m.text.isEmpty
                              ? SizedBox(
                                  width: 24,
                                  height: 16,
                                  child: BouncingDots(
                                    size: 3.5,
                                    color: colors.primary,
                                  ),
                                )
                              : Text(
                                  m.text,
                                  style: TextStyle(
                                    color: m.isError
                                        ? colors.onError
                                        : m.isUser
                                        ? colors.onPrimary
                                        : colors.textPrimary,
                                  ),
                                ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                child: BlocSelector<ChatCubit, ChatState, bool>(
                  selector: (s) => s.isSending,
                  builder: (context, sending) => Row(
                    children: [
                      Expanded(
                        child: CustomTextFormField(
                          controller: _controller,
                          keyboardType: TextInputType.text,
                          textInputAction: TextInputAction.send,
                          hintText: 'Ask your Tour Guide',
                          onSubmitted: (_) => _submit(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 50,
                        width: 50,
                        child: CircleAvatar(
                          backgroundColor: colors.primary,
                          child: IconButton(
                            onPressed: sending ? null : _submit,
                            icon: Icon(Icons.send, color: colors.onPrimary),
                          ),
                        ),
                      ),
                    ],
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
