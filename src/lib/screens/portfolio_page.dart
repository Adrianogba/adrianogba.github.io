import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/link.dart';

import '../localization/localization.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';

class PortfolioPage extends StatefulWidget {
  /// Aba exibida, que vem do endereço (ver [abaDaRota]).
  final int aba;

  /// Chamado quando o usuário troca de aba, para o endereço acompanhar.
  final ValueChanged<int> aoTrocarAba;

  const PortfolioPage({super.key, required this.aba, required this.aoTrocarAba});

  /// Caminho de cada aba no endereço, na ordem das abas.
  static const rotas = ['/', '/portfolio', '/curriculo'];

  /// A aba de um caminho; caminhos desconhecidos abrem o Início.
  static int abaDaRota(String? rota) {
    final i = rotas.indexOf((rota ?? '/').toLowerCase());
    return i < 0 ? 0 : i;
  }

  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage> with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  late final TabController _tabController;
  bool _showBackToTopButton = false;
  bool _cabecalhoRecolhido = false;
  bool _isLoading = true;

  /// Altura do cabeçalho expandido, guardada para o listener de rolagem saber
  /// quando o título do topo deve aparecer.
  double _alturaCabecalho = 460.0;

  /// Altura da faixa com as abas, reservada dentro do cabeçalho.
  static const double _alturaFaixaAbas = 64.0;

  static double _alturaCabecalhoPara(BuildContext context) => MediaQuery.sizeOf(context).width < HeroBanner.larguraCompacta ? 440.0 : 460.0;

  // Serviços
  final PublicationService _publicationService = PublicationService();
  final ExperienceService _experienceService = ExperienceService();
  final EducationService _educationService = EducationService();
  final SkillService _skillService = SkillService();
  final ContactService _contactService = ContactService();
  final AppProjectService _appProjectService = AppProjectService();
  final LibProjectService _libProjectService = LibProjectService();

  // Dados
  List<PublicationModel> _publications = [];
  List<ExperienceModel> _experiences = [];
  List<EducationModel> _educations = [];
  Map<String, List<SkillModel>> _skillsByCategory = {};
  List<ContactModel> _contacts = [];
  List<AppProjectModel> _apps = [];
  List<LibProjectModel> _libs = [];

  // Serviço de analytics
  final AnalyticsService _analyticsService = AnalyticsService();

  /// Idioma do conteúdo carregado: quando o usuário troca, recarrega.
  AppLanguage? _idiomaCarregado;

  /// Aba em exibição e o sentido da última troca (1 vai para a direita, -1
  /// para a esquerda), para o conteúdo deslizar como abas de um app.
  int _abaExibida = _abaInicio;

  /// Ordem das abas: Início (padrão), Portfólio e Currículo.
  static const int _abaInicio = 0;
  static const int _abaPortfolio = 1;
  static const int _abaCurriculo = 2;
  int _sentidoTroca = 1;

  @override
  void initState() {
    super.initState();
    _abaExibida = widget.aba;
    _tabController = TabController(length: 3, vsync: this, initialIndex: widget.aba)..addListener(_onTabChanged);
    _scrollController.addListener(() {
      // Só reconstrói quando o botão realmente entra ou sai de cena: antes isso
      // rodava a cada pixel de rolagem e refazia a página (e as imagens) inteira.
      final mostrarBotao = _scrollController.offset >= 300;
      final recolhido = _scrollController.offset >= _alturaCabecalho - kToolbarHeight - 64;
      if (mostrarBotao != _showBackToTopButton || recolhido != _cabecalhoRecolhido) {
        setState(() {
          _showBackToTopButton = mostrarBotao;
          _cabecalhoRecolhido = recolhido;
        });
      }
    });

    // Registrar visualização da tela
    _analyticsService.logScreenView('portfolio_page');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Ouve o idioma: os textos vêm dos serviços, então trocar o idioma exige
    // buscar o conteúdo de novo.
    final idioma = Provider.of<LanguageProvider>(context).currentLanguage;
    if (idioma != _idiomaCarregado) {
      _idiomaCarregado = idioma;
      _loadData(idioma);
    }
  }

  /// Cada aba tem seu próprio conteúdo na mesma rolagem, então ao trocar de aba
  /// a página volta ao topo.
  void _onTabChanged() {
    final nova = _tabController.index;
    if (nova == _abaExibida) return;
    setState(() {
      _sentidoTroca = nova > _abaExibida ? 1 : -1;
      _abaExibida = nova;
    });
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
    _analyticsService.logSectionView(const ['tab_home', 'tab_portfolio', 'tab_resume'][nova]);
    widget.aoTrocarAba(nova);
  }

  /// O endereço mudou por fora (link, voltar e avançar do navegador).
  @override
  void didUpdateWidget(PortfolioPage antigo) {
    super.didUpdateWidget(antigo);
    if (widget.aba != _tabController.index) _tabController.animateTo(widget.aba);
  }

  Future<void> _loadData(AppLanguage idioma) async {
    // O indicador de tela cheia é só para a primeira carga; numa troca de
    // idioma o conteúdo antigo fica na tela até o novo chegar.

    // Carregar tudo em paralelo: em série cada serviço espera o anterior e a
    // página demora vários segundos para aparecer.
    final results = await Future.wait([
      _publicationService.getPublications(idioma),
      _experienceService.getExperiences(idioma),
      _educationService.getEducations(idioma),
      _skillService.getSkillsByCategory(),
      _contactService.getContacts(),
      _appProjectService.getApps(idioma),
      _libProjectService.getLibs(idioma),
    ]);

    // Descarta a resposta se o idioma mudou de novo enquanto carregava.
    if (!mounted || idioma != _idiomaCarregado) return;

    // Atualizar estado
    setState(() {
      _publications = results[0] as List<PublicationModel>;
      _experiences = results[1] as List<ExperienceModel>;
      _educations = results[2] as List<EducationModel>;
      _skillsByCategory = results[3] as Map<String, List<SkillModel>>;
      _contacts = results[4] as List<ContactModel>;
      _apps = results[5] as List<AppProjectModel>;
      _libs = results[6] as List<LibProjectModel>;
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    _scrollController.animateTo(0, duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);

    // Registrar evento de voltar ao topo
    _analyticsService.logSectionView('scroll_to_top');
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final strings = AppLocalizations(languageProvider.currentLanguage);
    // O tema padrão é ThemeMode.system, então themeProvider.isDarkMode só
    // responde ao modo escolhido à mão. Aqui vale o brilho que está valendo.
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    _alturaCabecalho = _alturaCabecalhoPara(context);
    final coresDoTopo = HeroColors.of(context);

    return Scaffold(
      floatingActionButton: _showBackToTopButton
          ? Padding(
              // Ajustar posição do botão para não sobrepor a barra flutuante
              padding: const EdgeInsets.only(bottom: 80),
              child: Tooltip(
                message: strings.get('backToTop'),
                child: GlassIconButton(
                  useOwnLayer: true,
                  size: 46,
                  iconSize: 22,
                  semanticLabel: strings.get('backToTop'),
                  icon: const Icon(Icons.arrow_upward_rounded),
                  onPressed: _scrollToTop,
                ),
              ),
            )
          : null,
      // Brilhos fixos atrás do conteúdo: é o que o vidro flutuante refrata.
      body: GlassBackdrop(
        child: Stack(
          children: [
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : Scrollbar(
                    controller: _scrollController,
                    thickness: 8.0,
                    radius: const Radius.circular(10),
                    thumbVisibility: true,
                    interactive: true,
                    child: CustomScrollView(
                      controller: _scrollController,
                      slivers: [
                        SliverAppBar(
                          expandedHeight: _alturaCabecalho,
                          floating: false,
                          pinned: true,
                          backgroundColor: coresDoTopo.background,
                          foregroundColor: coresDoTopo.foreground,
                          surfaceTintColor: Colors.transparent,
                          actions: [
                            // Botão para alternar o tema: o novo tema se abre em
                            // bolha a partir do próprio botão.
                            Builder(
                              builder: (botaoContext) => _BotaoDeVidro(
                                icone: isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                                dica: isDarkMode ? strings.get('lightMode') : strings.get('darkMode'),
                                aoTocar: () {
                                  final caixa = botaoContext.findRenderObject() as RenderBox;
                                  final centro = caixa.localToGlobal(caixa.size.center(Offset.zero));
                                  final brilho = Theme.of(context).brightness;
                                  ThemeReveal.of(context).trocar(centro, () => themeProvider.toggleTheme(brilho));
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Botão para abrir o diálogo de seleção de idioma
                            _BotaoDeVidro(icone: Icons.translate_rounded, dica: strings.get('selectLanguage'), aoTocar: () => showLanguagePicker(context)),
                            const SizedBox(width: 12),
                          ],
                          // Título só aparece quando o cabeçalho encolhe.
                          title: AnimatedOpacity(
                            duration: const Duration(milliseconds: 200),
                            opacity: _cabecalhoRecolhido ? 1 : 0,
                            child: _TituloRecolhido(jobTitle: strings.get('jobTitle'), cor: coresDoTopo.foreground),
                          ),
                          bottom: PreferredSize(
                            preferredSize: const Size.fromHeight(_alturaFaixaAbas),
                            // Fundo sólido: ao rolar, esta faixa passa por cima
                            // do conteúdo do cabeçalho e não pode deixá-lo aparecer.
                            child: Container(
                              color: coresDoTopo.background,
                              padding: const EdgeInsets.only(top: 6, bottom: 14),
                              child: PillTabBar(
                                controller: _tabController,
                                labels: [strings.get('tabHome'), strings.get('tabPortfolio'), strings.get('tabResume')],
                              ),
                            ),
                          ),
                          flexibleSpace: FlexibleSpaceBar(
                            collapseMode: CollapseMode.parallax,
                            background: HeroBanner(jobTitle: strings.get('jobTitle')),
                          ),
                        ),
                        SliverToBoxAdapter(
                          // Recorta o conteúdo que desliza para fora da tela.
                          child: ClipRect(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 380),
                              switchInCurve: Curves.easeInOutCubic,
                              switchOutCurve: Curves.easeInOutCubic,
                              layoutBuilder: (atual, anteriores) => Stack(alignment: Alignment.topCenter, children: [...anteriores, ?atual]),
                              // Como abas de um app: indo para a direita, o novo
                              // conteúdo entra pela direita e o antigo sai pela
                              // esquerda; voltando, o contrário.
                              transitionBuilder: (child, animation) {
                                final entrando = child.key == ValueKey<int>(_abaExibida);
                                final sentido = (entrando ? _sentidoTroca : -_sentidoTroca).toDouble();
                                // Desliza só um pouco e esmaece: a troca fica
                                // leve, sem a página inteira atravessar a tela.
                                return FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: Tween<Offset>(begin: Offset(sentido * 0.08, 0), end: Offset.zero).animate(animation),
                                    child: child,
                                  ),
                                );
                              },
                              child: SizedBox(
                                key: ValueKey<int>(_abaExibida),
                                width: double.infinity,
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Center(
                                    child: ConstrainedBox(
                                      // O portfólio é um mosaico e aproveita telas
                                      // largas; o currículo é texto corrido e fica
                                      // mais legível em coluna estreita.
                                      constraints: BoxConstraints(maxWidth: _abaExibida == _abaPortfolio ? 1180 : 800),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          // Cada bloco da aba entra em cascata.
                                          for (final (i, bloco) in switch (_abaExibida) {
                                            _abaPortfolio => _buildPortfolioTab(strings),
                                            _abaCurriculo => _buildResumeTab(strings),
                                            _ => [HomeOverview(strings: strings)],
                                          }.indexed)
                                            Entrada(atraso: Entrada.emCascata(i, passoMs: 40, maximoMs: 320), child: bloco),

                                          SiteFooter(strings: strings),

                                          // Espaço adicional no final da página para evitar que a barra flutuante sobreponha o conteúdo
                                          const SizedBox(height: 100),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
            // Contatos em pílulas de vidro soltas, flutuando sobre o conteúdo.
            // Só aparecem depois do carregamento, senão ficam visíveis e vazias.
            if (!_isLoading)
              Positioned(
                left: 0,
                right: 0,
                bottom: 16,
                child: Center(
                  // Sobem por último, depois do topo e do conteúdo.
                  child: Entrada(
                    atraso: const Duration(milliseconds: 650),
                    duracao: const Duration(milliseconds: 650),
                    deslocamento: 36,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      clipBehavior: Clip.none,
                      child: Row(mainAxisSize: MainAxisSize.min, spacing: 8, children: _buildContactsSection()),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Aba de portfólio: aplicativos e bibliotecas publicadas.
  List<Widget> _buildPortfolioTab(AppLocalizations strings) {
    return [
      SectionTitle(title: strings.get('apps')),
      SelectableText(strings.get('appsIntro'), style: const TextStyle(fontSize: 15, height: 1.5)),
      const SizedBox(height: 16),
      ProjectGrid(
        children: [for (final app in _apps) AppProjectCard(app: app, strings: strings)],
      ),
      const SizedBox(height: 32),

      SectionTitle(title: strings.get('libraries')),
      SelectableText(strings.get('librariesIntro'), style: const TextStyle(fontSize: 15, height: 1.5)),
      const SizedBox(height: 16),
      ProjectGrid(
        children: [for (final lib in _libs) LibProjectCard(lib: lib, strings: strings)],
      ),
    ];
  }

  /// Aba de currículo: sobre, habilidades, experiência, educação, publicações
  /// e idiomas.
  List<Widget> _buildResumeTab(AppLocalizations strings) {
    return [
      // Seção Sobre Mim
      SectionTitle(title: strings.get('aboutMe')),
      SelectableText(strings.get('aboutMeContent'), style: const TextStyle(fontSize: 16, height: 1.5), textAlign: TextAlign.justify),
      const SizedBox(height: 32),

      // Seção Habilidades
      SectionTitle(title: strings.get('skills')),
      ..._buildSkillsSection(strings),
      const SizedBox(height: 32),

      // Seção Experiência Profissional
      SectionTitle(title: strings.get('experience')),
      ..._buildExperienceSection(),
      const SizedBox(height: 16),

      // Seção Educação
      SectionTitle(title: strings.get('education')),
      ..._buildEducationSection(),
      const SizedBox(height: 16),

      // Seção Publicações
      SectionTitle(title: strings.get('publications')),
      ..._buildPublicationsSection(),
      const SizedBox(height: 16),

      // Seção Idiomas
      SectionTitle(title: strings.get('languages')),
      Center(
        child: Wrap(
          spacing: 8.0,
          runSpacing: 8.0,
          alignment: WrapAlignment.center,
          children: [
            LanguageChip(language: strings.get('portuguese'), level: strings.get('native')),
            LanguageChip(language: strings.get('english'), level: strings.get('advanced')),
            LanguageChip(language: strings.get('spanish'), level: strings.get('basic')),
            LanguageChip(language: strings.get('german'), level: strings.get('basic')),
            LanguageChip(language: 'LIBRAS', level: strings.get('basic')),
          ],
        ),
      ),
      const SizedBox(height: 32),
    ];
  }

  /// Habilidades por área (Mobile, Backend, Web, ...), cada grupo com seu
  /// título, na ordem em que o serviço entrega.
  List<Widget> _buildSkillsSection(AppLocalizations strings) {
    final estiloGrupo = TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 0.4, color: Theme.of(context).colorScheme.primary);
    return [
      for (final MapEntry(key: grupo, value: habilidades) in _skillsByCategory.entries) ...[
        Text(strings.get('skillGroup_$grupo').toUpperCase(), style: estiloGrupo),
        const SizedBox(height: 8),
        Wrap(spacing: 8.0, runSpacing: 8.0, children: [for (final skill in habilidades) SkillChip(label: skill.name)]),
        const SizedBox(height: 16),
      ],
    ];
  }

  List<Widget> _buildExperienceSection() {
    final List<Widget> widgets = [];

    for (final experience in _experiences) {
      widgets.add(
        PortfolioItemCard(
          title: experience.position,
          subtitle: experience.company,
          subtitleUrl: experience.companyUrl,
          period: experience.period,
          description: experience.description,
        ),
      );
      widgets.add(const SizedBox(height: 16));
    }

    return widgets;
  }

  List<Widget> _buildEducationSection() {
    final List<Widget> widgets = [];

    for (final education in _educations) {
      widgets.add(
        PortfolioItemCard(
          title: education.degree,
          subtitle: education.institution,
          subtitleUrl: education.institutionUrl,
          period: education.period,
          description: education.description ?? '',
        ),
      );
      widgets.add(const SizedBox(height: 16));
    }

    return widgets;
  }

  List<Widget> _buildPublicationsSection() {
    final List<Widget> widgets = [];

    // Exibir publicações em uma única coluna
    for (final publication in _publications) {
      widgets.add(
        PortfolioItemCard(
          title: publication.title,
          subtitle: publication.journal,
          period: publication.year,
          description: publication.description,
          url: publication.url,
          isPublication: true,
        ),
      );
      widgets.add(const SizedBox(height: 16));
    }

    return widgets;
  }

  List<Widget> _buildContactsSection() {
    // São só três: dividem a barra por igual, sempre com o texto, e maiores
    // para o dedo no celular.
    final visiveis = _contacts.where((c) => c.url != null).length;
    final largura = ((MediaQuery.sizeOf(context).width - 32 - 8 * (visiveis - 1)) / visiveis).clamp(96.0, 168.0);
    return [
      for (final contato in _contacts.where((c) => c.url != null))
        // Link gera um <a> de verdade na web (abrir em outra aba, ver o endereço).
        Link(
          uri: Uri.parse(contato.url!),
          target: LinkTarget.blank,
          builder: (context, abrir) => GlassPill(
            icon: contato.icon,
            label: contato.label,
            width: largura,
            height: 52,
            onTap: () {
              _analyticsService.logContactClick(contato.label);
              abrir?.call();
            },
          ),
        ),
    ];
  }
}

/// Botão redondo de vidro líquido do topo (tema e idioma).
class _BotaoDeVidro extends StatelessWidget {
  final IconData icone;
  final String dica;
  final VoidCallback aoTocar;

  const _BotaoDeVidro({required this.icone, required this.dica, required this.aoTocar});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Tooltip(
        message: dica,
        child: GlassIconButton(
          size: 40,
          iconSize: 20,
          iconColor: HeroColors.of(context).foreground,
          semanticLabel: dica,
          icon: Icon(icone),
          onPressed: aoTocar,
        ),
      ),
    );
  }
}

/// Na barra recolhida mostra "Adriano Pontes - cargo" quando a largura
/// permite; se não couber, mostra só o nome.
class _TituloRecolhido extends StatelessWidget {
  final String jobTitle;
  final Color cor;

  const _TituloRecolhido({required this.jobTitle, required this.cor});

  @override
  Widget build(BuildContext context) {
    final estilo = TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.5, color: cor, fontSize: 18);

    return LayoutBuilder(
      builder: (context, constraints) {
        const nome = 'Adriano Pontes';
        final completo = '$nome - $jobTitle';
        final medida = TextPainter(
          text: TextSpan(text: completo, style: estilo),
          maxLines: 1,
          textDirection: TextDirection.ltr,
        )..layout();
        final cabe = medida.width <= constraints.maxWidth;
        return Text(cabe ? completo : nome, style: estilo, maxLines: 1, overflow: TextOverflow.ellipsis);
      },
    );
  }
}
