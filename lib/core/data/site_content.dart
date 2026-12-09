import 'package:flutter/material.dart';

import 'demo_properties.dart';

const String siteName = 'Strong Tower Real Estate';
const String siteTagline = 'Imóveis com confiança em Maputo';
const String sitePhone = '+258 87 872 0015';
const String sitePhoneLink = 'tel:+258878720015';
const String siteWhatsappLink = 'https://wa.me/258878720015';
const String siteEmail = 'comercial@strongtower.obiuba.com';
const String siteAddress = 'Bairro Polana Cimento, Maputo, Moçambique';
const String siteHours = 'Seg–Sex · 9h00–16h00 · Sáb · 9h00–13h00';
const String siteDomain = 'www.strongtower.obiuba.com';

final String heroImageUrl = img('1600585154340-be6161a56a0c', width: 1900);
final String ctaImageUrl = img('1600607687939-ce8a6c25118c', width: 1600);

class SiteStat {
  const SiteStat(this.value, this.label);

  final String value;
  final String label;
}

const List<SiteStat> siteStats = [
  SiteStat('14+', 'Imóveis disponíveis'),
  SiteStat('12', 'Bairros cobertos'),
  SiteStat('10+', 'Anos de experiência'),
  SiteStat('250+', 'Clientes satisfeitos'),
];

class Neighborhood {
  const Neighborhood(this.name, this.imageUrl, this.propertyCount);

  final String name;
  final String imageUrl;
  final int propertyCount;
}

final List<Neighborhood> neighborhoods = [
  Neighborhood('Polana Cimento', img('1512917774080-9991f1c4c750'), 3),
  Neighborhood('Sommerschield', img('1613490493576-7fde63acd811'), 2),
  Neighborhood('Costa do Sol', img('1502672260266-1c1ef2d93688'), 4),
  Neighborhood('Triunfo', img('1600585152220-90363fe7e115'), 2),
  Neighborhood('Matola', img('1600047509782-20d39509f26d'), 3),
  Neighborhood('Malhangalene', img('1560185127-6ed189bf02f4'), 2),
];

class ValueProp {
  const ValueProp(this.icon, this.title, this.description);

  final IconData icon;
  final String title;
  final String description;
}

const List<ValueProp> valueProps = [
  ValueProp(
    Icons.verified_outlined,
    'Imóveis selecionados',
    'Cada propriedade é visitada e validada pela nossa equipa antes de entrar no portal.',
  ),
  ValueProp(
    Icons.location_on_outlined,
    'Localizações premium',
    'Concentramo-nos nos bairros mais valorizados de Maputo, Matola e arredores.',
  ),
  ValueProp(
    Icons.support_agent_outlined,
    'Aconselhamento personalizado',
    'Acompanhamos todo o processo, da primeira visita à assinatura da escritura.',
  ),
  ValueProp(
    Icons.handshake_outlined,
    'Transparência total',
    'Preços claros, documentação verificada e comunicação directa com o consultor.',
  ),
];

class Testimonial {
  const Testimonial(this.name, this.role, this.quote);

  final String name;
  final String role;
  final String quote;
}

const List<Testimonial> testimonials = [
  Testimonial(
    'Maria Salvador',
    'Proprietária em Sommerschield',
    'A Strong Tower encontrou a casa perfeita para a nossa família. Profissionais, honestos e sempre disponíveis. Recomendo sem dúvida!',
  ),
  Testimonial(
    'Carlos Alberto',
    'Empresário',
    'Profissionalismo total na compra do meu escritório comercial. Muito obrigado pelo acompanhamento!',
  ),
  Testimonial(
    'João M.',
    'Investidor',
    'Conseguiram vender o meu apartamento em tempo recorde e com o melhor preço do mercado.',
  ),
];
