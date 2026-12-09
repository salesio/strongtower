import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/data/site_content.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_select.dart';
import '../../core/widgets/page_banner.dart';

class ContactPage extends StatefulWidget {
  const ContactPage({super.key});

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _message = TextEditingController();
  String _subject = 'compra';

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _message.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    showDialog<void>(
      context: context,
      useRootNavigator: true,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Mensagem enviada'),
        content: const Text(
          'Obrigado pelo seu contacto. A equipa da Strong Tower entrará em '
          'contacto consigo nas próximas 24 horas úteis.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );

    _formKey.currentState!.reset();
    _name.clear();
    _email.clear();
    _phone.clear();
    _message.clear();
    setState(() => _subject = 'compra');
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobile;

    return Column(
      children: [
        const PageBanner(
          eyebrow: 'Contacto',
          title: 'Fale com a nossa equipa',
          subtitle:
              'Estamos disponíveis para responder às suas questões, marcar '
              'visitas e ajudá-lo a encontrar o imóvel ideal.',
        ),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 20 : 32,
            vertical: isMobile ? 44 : 64,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1280),
              child: isMobile
                  ? Column(
                      children: [
                        _ContactForm(
                          formKey: _formKey,
                          name: _name,
                          email: _email,
                          phone: _phone,
                          message: _message,
                          subject: _subject,
                          onSubject: (value) =>
                              setState(() => _subject = value),
                          onSubmit: _submit,
                        ),
                        const SizedBox(height: 24),
                        const _ContactInfo(),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 6,
                          child: _ContactForm(
                            formKey: _formKey,
                            name: _name,
                            email: _email,
                            phone: _phone,
                            message: _message,
                            subject: _subject,
                            onSubject: (value) =>
                                setState(() => _subject = value),
                            onSubmit: _submit,
                          ),
                        ),
                        const SizedBox(width: 28),
                        const Expanded(flex: 4, child: _ContactInfo()),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ContactForm extends StatelessWidget {
  const _ContactForm({
    required this.formKey,
    required this.name,
    required this.email,
    required this.phone,
    required this.message,
    required this.subject,
    required this.onSubject,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController name;
  final TextEditingController email;
  final TextEditingController phone;
  final TextEditingController message;
  final String subject;
  final ValueChanged<String> onSubject;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Envie-nos uma mensagem',
              style: TextStyle(
                color: AppColors.ink,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Preencha o formulário e responderemos com a maior brevidade.',
              style: TextStyle(color: AppColors.muted, fontSize: 13.5),
            ),
            const SizedBox(height: 22),
            _label('Nome completo'),
            TextFormField(
              controller: name,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                hintText: 'O seu nome',
                prefixIcon: Icon(Icons.person_outline, size: 19),
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Indique o seu nome.'
                  : null,
            ),
            const SizedBox(height: 16),
            _label('Email'),
            TextFormField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                hintText: 'nome@exemplo.com',
                prefixIcon: Icon(Icons.mail_outline, size: 19),
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return 'Indique o seu email.';
                if (!text.contains('@') || !text.contains('.')) {
                  return 'Indique um email válido.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _label('Telefone / WhatsApp'),
            TextFormField(
              controller: phone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                hintText: '+258 84 000 0000',
                prefixIcon: Icon(Icons.call_outlined, size: 19),
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Indique o seu contacto telefónico.'
                  : null,
            ),
            const SizedBox(height: 16),
            _label('Assunto'),
            AppSelect(
              value: subject,
              hint: 'Selecione o assunto',
              options: const [
                AppSelectOption('compra', 'Quero comprar'),
                AppSelectOption('arrendamento', 'Quero arrendar'),
                AppSelectOption('venda', 'Quero vender'),
                AppSelectOption('avaliacao', 'Pedir avaliação'),
                AppSelectOption('outro', 'Outro assunto'),
              ],
              onChanged: onSubject,
            ),
            const SizedBox(height: 16),
            _label('Mensagem'),
            TextFormField(
              controller: message,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: 'Conte-nos o que procura...',
                alignLabelWithHint: true,
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Escreva a sua mensagem.'
                  : null,
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onSubmit,
                icon: const Icon(Icons.send_rounded, size: 18),
                label: const Text('Enviar mensagem'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.ink,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _ContactInfo extends StatelessWidget {
  const _ContactInfo();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Informações de contacto',
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 20),
              _InfoTile(
                icon: Icons.location_on_outlined,
                title: 'Endereço',
                value: siteAddress,
              ),
              _InfoTile(
                icon: Icons.call_outlined,
                title: 'Telefone',
                value: sitePhone,
                onTap: () => launchUrl(Uri.parse(sitePhoneLink)),
              ),
              _InfoTile(
                icon: Icons.mail_outline,
                title: 'Email',
                value: siteEmail,
                onTap: () => launchUrl(Uri.parse('mailto:$siteEmail')),
              ),
              const _InfoTile(
                icon: Icons.schedule_outlined,
                title: 'Horário',
                value: siteHours,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.ink,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.chat_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Prefere falar por WhatsApp?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'A forma mais rápida de obter resposta da nossa equipa comercial.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => launchUrl(Uri.parse(siteWhatsappLink)),
                  icon: const Icon(Icons.chat_outlined, size: 18),
                  label: const Text('Abrir WhatsApp'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: AppColors.primaryDark),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: content,
    );
  }
}
