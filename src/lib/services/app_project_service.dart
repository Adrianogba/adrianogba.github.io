import '../models/app_project_model.dart';
import '../providers/language_provider.dart';

/// Política de privacidade única dos apps publicados por mim, em
/// web/privacidade/. Vale para todos (é o link informado nas lojas e no AdMob):
/// ao listar um app meu, use `privacyPolicyUrl: privacyPolicyUrl`.
const String privacyPolicyUrl = 'https://adrianogba.is-a.dev/privacidade/';

/// Links fixos, iguais em todos os idiomas.
const String _selicStoreUrl = 'https://play.google.com/store/apps/details?id=adrianogba.selic';
const String _banricardStoreUrl = 'https://play.google.com/store/apps/details?id=br.com.sejavero.banricardmulti';
const String _selicAppStoreUrl = 'https://apps.apple.com/app/selic-agora-taxa-cdi-e-copom/id6835103999';
const String _banricardAppStoreUrl = 'https://apps.apple.com/br/app/banricard-multi/id6800410716';
const String _moaiArticleUrl = 'https://dock.tech/fluid/blog/cards-and-credit/autoatendimento-em-tempos-de-pandemia/?ac=1';
const String _selicShot = 'assets/screens/selic-agora.webp';
const String _banricardShot = 'assets/screens/banricard-multi.webp';

/// Meus apps publicados nas lojas (Google Play e App Store).
const String _favtrackerPlay = 'https://play.google.com/store/apps/details?id=adrianogba.favtracker';
const String _favtrackerAppStore = 'https://apps.apple.com/app/id6840381331';
const String _favtrackerWeb = 'https://favtracker.web.app';
const String _ouroPlay = 'https://play.google.com/store/apps/details?id=adrianogba.ouro';
const String _ouroAppStore = 'https://apps.apple.com/app/id6839444499';
const String _dolarAppStore = 'https://apps.apple.com/app/id6838938368';
const String _inflacaoAppStore = 'https://apps.apple.com/app/id6839566475';
const String _tesouroAppStore = 'https://apps.apple.com/app/id6839445050';
const String _gasolinaAppStore = 'https://apps.apple.com/app/id6839444967';
const String _ipKitPlay = 'https://play.google.com/store/apps/details?id=adrianogba.ipkit';
const String _ipKitAppStore = 'https://apps.apple.com/app/id6840618416';
const String _eleicoesPlay = 'https://play.google.com/store/apps/details?id=adrianogba.eleicoes';
const String _eleicoesAppStore = 'https://apps.apple.com/app/id6835155620';
const String _doarSanguePlay = 'https://play.google.com/store/apps/details?id=adrianogba.doarSangue';
const String _doarSangueAppStore = 'https://apps.apple.com/app/id6835479092';
const String _desconectaAppStore = 'https://apps.apple.com/app/id6844333551';

const String _voluntarioSiteUrl = 'https://sites.google.com/view/mpes-2024-2-g3/in%C3%ADcio';

class AppProjectService {
  /// Retorna os aplicativos do portfólio no idioma atual.
  Future<List<AppProjectModel>> getApps(AppLanguage currentLanguage) async {
    if (currentLanguage == AppLanguage.german) {
      return _getGermanApps();
    } else if (currentLanguage == AppLanguage.english) {
      return _getEnglishApps();
    } else if (currentLanguage == AppLanguage.spanish) {
      return _getSpanishApps();
    } else {
      return _getPortugueseApps();
    }
  }

  /// Aplicativos em português
  List<AppProjectModel> _getPortugueseApps() {
    return [
      const AppProjectModel(
        name: 'Selic Agora',
        description: 'Aplicativo para acompanhar a taxa Selic, com gráfico do histórico, seleção de intervalo de datas e explicação sobre o indicador, com dados do Banco Central. Disponível em português e inglês.',
        storeUrl: _selicStoreUrl,
        appStoreUrl: _selicAppStoreUrl,
        privacyPolicyUrl: privacyPolicyUrl,
        screenshot: _selicShot,
      ),
      const AppProjectModel(
        name: 'FavTracker',
        description: 'Séries, filmes, animes, livros, jogos, música e podcasts numa lista só, com calendário de estreias e aviso de episódio novo. No celular, no tablet e no navegador, grátis e sem conta.',
        storeUrl: _favtrackerPlay,
        appStoreUrl: _favtrackerAppStore,
        websiteUrl: _favtrackerWeb,
        websiteLabel: 'favtracker.web.app',
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Ouro Agora',
        description: 'Cotação do ouro ao vivo por grama, quilate e moeda, com calculadora de joias, gráficos, a carteira "Meu ouro" e alertas de preço. Tudo roda no aparelho, sem backend.',
        storeUrl: _ouroPlay,
        appStoreUrl: _ouroAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Dólar Já',
        description: 'Cotação do dólar ao vivo contra mais de 150 moedas, com dólar turismo e PTAX, conversor com IOF, gráficos e alertas de alta e de queda. Tudo roda no aparelho, sem backend.',
        appStoreUrl: _dolarAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Inflação Agora',
        description: 'IPCA, IGP-M, INPC e outros índices de inflação do Brasil, com gráficos, comparação entre índices, correção de valores desde 1980, reajuste de aluguel e alertas de divulgação. Sem backend e sem login.',
        appStoreUrl: _inflacaoAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Tesouro Direto Agora',
        description: 'Taxas e preços do Tesouro Direto ao vivo, com gráficos desde a emissão, comparação de títulos, carteira sem login com IR estimado e simulador contra CDB e poupança.',
        appStoreUrl: _tesouroAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Gasolina Agora',
        description: 'Mapa de postos e preços de combustíveis do Brasil com os dados abertos da ANP, lidos pelo próprio app, sem servidor no meio. Gasolina, etanol e GNV, em português, inglês e espanhol.',
        appStoreUrl: _gasolinaAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'IP Kit',
        description: 'Ferramentas de Wi-Fi e rede: consulta de IP, scanner de dispositivos da rede local, teste de velocidade e ping.',
        storeUrl: _ipKitPlay,
        appStoreUrl: _ipKitAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Eleições Brasil',
        description: 'Transparência eleitoral com dados abertos: resultados das eleições desde 1994 por estado e cidade, candidatos, políticos e finanças de campanha. Apps em Flutter servidos por uma API em Go.',
        storeUrl: _eleicoesPlay,
        appStoreUrl: _eleicoesAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Posso Doar Sangue?',
        description: 'Questionário para descobrir se você pode doar sangue no Brasil, uma pergunta por vez, como na triagem dos hemocentros.',
        storeUrl: _doarSanguePlay,
        appStoreUrl: _doarSangueAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Desconecta',
        description: 'Bloqueador de apps para detox digital: regras por horário e por limite diário com o Tempo de Uso do iPhone, uma pausa antes de abrir o app e sessões de foco e Pomodoro.',
        appStoreUrl: _desconectaAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Banricard Multi',
        description: 'Aplicativo do cartão Banricard Multibenefícios: consulta dos saldos das carteiras de benefícios, extrato e compras realizadas, desbloqueio do cartão, consulta e alteração de senha, bloqueio em caso de perda ou roubo e aprovação do cartão virtual.',
        storeUrl: _banricardStoreUrl,
        appStoreUrl: _banricardAppStoreUrl,
        screenshot: _banricardShot,
      ),
      const AppProjectModel(
        name: 'CheckGo: Autoatendimento para cartões private label',
        description: 'Aplicativo de totem de autoatendimento com pagamento de faturas via PIX e cartão de débito, consulta de saldo e limite de crédito, gestão do cartão e de parcelamentos, contratação de seguros, onboarding digital, troca de senha e quitação de dívidas.',
      ),
      const AppProjectModel(
        name: 'MOAI: Autoatendimento para cartões private label',
        description: 'Aplicativo de totem de autoatendimento com pagamento de faturas por cartão de débito, quitação e renegociação de dívidas, onboarding de clientes, reconhecimento facial e carrossel de imagens promocionais para publicidade na loja. Ampliou a autonomia do cliente, agilizou os serviços financeiros e criou mais um canal para campanhas de marketing.',
        websiteUrl: _moaiArticleUrl,
        websiteLabel: 'Artigo',
      ),
      const AppProjectModel(
        name: 'MOAI: Autoatendimento para pedidos de lanches',
        description: 'Aplicativo de totem de autoatendimento para o varejo, em que o próprio cliente navega pelos produtos, monta o pedido e conclui a compra por uma interface sensível ao toque.',
        websiteUrl: _moaiArticleUrl,
        websiteLabel: 'Artigo',
      ),
      const AppProjectModel(
        name: 'Voluntário Conectado',
        description: 'Plataforma de tecnologia social que conecta voluntários a organizações sem fins lucrativos, com backend em Spring Boot e aplicativo multiplataforma em Flutter. Desenvolvido na disciplina de Aprendizagem Baseada em Problemas (PBL) do Mestrado em Engenharia de Software da CESAR School e registrado no INPI, que garante a autoria por meio de um hash criptográfico do código-fonte.',
        websiteUrl: _voluntarioSiteUrl,
        websiteLabel: 'Site do projeto',
      ),
    ];
  }

  /// Aplicativos em inglês
  List<AppProjectModel> _getEnglishApps() {
    return [
      const AppProjectModel(
        name: 'Selic Agora',
        description: 'App for following the Brazilian Selic interest rate, with a chart of its history, date range selection and an explanation of the indicator, using Central Bank data. Available in Portuguese and English.',
        storeUrl: _selicStoreUrl,
        appStoreUrl: _selicAppStoreUrl,
        privacyPolicyUrl: privacyPolicyUrl,
        screenshot: _selicShot,
      ),
      const AppProjectModel(
        name: 'FavTracker',
        description: 'TV shows, movies, anime, books, games, music and podcasts in one list, with a release calendar and new episode alerts. On phone, tablet and web, free and without an account.',
        storeUrl: _favtrackerPlay,
        appStoreUrl: _favtrackerAppStore,
        websiteUrl: _favtrackerWeb,
        websiteLabel: 'favtracker.web.app',
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Gold Now',
        description: 'Live gold price by gram, karat and currency, with a jewelry calculator, charts, a "My gold" portfolio and price alerts. Everything runs on the device, with no backend.',
        storeUrl: _ouroPlay,
        appStoreUrl: _ouroAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Dollar Now',
        description: 'Live dollar rate against 150+ currencies, with Brazil\'s tourist rate and PTAX, a converter with card tax, charts and rise and fall alerts. Everything runs on the device, with no backend.',
        appStoreUrl: _dolarAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Inflação Agora',
        description: 'Brazil\'s inflation indexes (IPCA, IGP-M, INPC and more), with charts, index comparison, value adjustment since 1980, rent adjustment and release alerts. No backend and no login.',
        appStoreUrl: _inflacaoAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Brazil Treasury Bonds',
        description: 'Live rates and prices of Brazil\'s Treasury Direct bonds, with charts since issue, bond comparison, a login-free portfolio with estimated tax and a simulator against bank CDs and savings.',
        appStoreUrl: _tesouroAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Brazil Gas Now',
        description: 'Map of Brazil\'s gas stations and fuel prices from ANP open data, read by the app itself with no server in between. Gasoline, ethanol and CNG, in Portuguese, English and Spanish.',
        appStoreUrl: _gasolinaAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'IP Kit',
        description: 'Wi-Fi and network tools: IP lookup, local network device scanner, speed test and ping.',
        storeUrl: _ipKitPlay,
        appStoreUrl: _ipKitAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Brazil Elections & Politicians',
        description: 'Electoral transparency with open data: election results since 1994 by state and city, candidates, politicians and campaign finance. Flutter apps served by a Go API.',
        storeUrl: _eleicoesPlay,
        appStoreUrl: _eleicoesAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Can I Donate Blood? Brazil',
        description: 'A questionnaire to find out whether you can donate blood in Brazil, one question at a time, like the screening at blood centers.',
        storeUrl: _doarSanguePlay,
        appStoreUrl: _doarSangueAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Desconecta',
        description: 'An app blocker for a digital detox: schedule and daily limit rules with iPhone Screen Time, a pause before opening an app, and focus and Pomodoro sessions.',
        appStoreUrl: _desconectaAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Banricard Multi',
        description: 'App for the Banricard multi-benefit card: benefit wallet balances, statement and card purchases, card activation, password lookup and change, blocking in case of loss or theft, and virtual card approval.',
        storeUrl: _banricardStoreUrl,
        appStoreUrl: _banricardAppStoreUrl,
        screenshot: _banricardShot,
      ),
      const AppProjectModel(
        name: 'CheckGo: Self-checkout app for private label credit cards',
        description: 'Self-service kiosk application featuring bill payments via PIX and debit card, balance and credit limit inquiries, card and installment plan management, insurance enrollment, digital onboarding, password changes and debt settlement.',
      ),
      const AppProjectModel(
        name: 'MOAI: Self-checkout app for private label credit cards',
        description: 'Self-service kiosk application featuring debit card bill payments, debt settlement and renegotiation, customer onboarding, facial recognition and promotional image carousels for in-store advertising. Enhanced customer autonomy while streamlining financial services and providing an additional channel for marketing campaigns.',
        websiteUrl: _moaiArticleUrl,
        websiteLabel: 'Article',
      ),
      const AppProjectModel(
        name: 'MOAI: Self-checkout app for food ordering',
        description: 'Self-checkout kiosk application for retail environments, enabling customers to independently place orders, browse products and complete purchases through an interactive touchscreen interface.',
        websiteUrl: _moaiArticleUrl,
        websiteLabel: 'Article',
      ),
      const AppProjectModel(
        name: 'Voluntário Conectado',
        description: 'A social technology platform designed to connect volunteers with non-profit organizations, built with a Spring Boot backend and a Flutter multiplatform application. Developed as part of a Problem-Based Learning (PBL) course in the Master\'s Degree in Software Engineering at CESAR School and officially registered with the INPI, ensuring authorship through a cryptographic hash of the source code.',
        websiteUrl: _voluntarioSiteUrl,
        websiteLabel: 'Project website',
      ),
    ];
  }

  /// Aplicativos em espanhol
  List<AppProjectModel> _getSpanishApps() {
    return [
      const AppProjectModel(
        name: 'Selic Agora',
        description: 'Aplicación para seguir la tasa Selic, con gráfico del histórico, selección de intervalo de fechas y explicación del indicador, con datos del Banco Central de Brasil. Disponible en portugués e inglés.',
        storeUrl: _selicStoreUrl,
        appStoreUrl: _selicAppStoreUrl,
        privacyPolicyUrl: privacyPolicyUrl,
        screenshot: _selicShot,
      ),
      const AppProjectModel(
        name: 'FavTracker',
        description: 'Series, películas, animes, libros, juegos, música y podcasts en una sola lista, con calendario de estrenos y aviso de episodio nuevo. En el móvil, la tablet y el navegador, gratis y sin cuenta.',
        storeUrl: _favtrackerPlay,
        appStoreUrl: _favtrackerAppStore,
        websiteUrl: _favtrackerWeb,
        websiteLabel: 'favtracker.web.app',
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Oro Ahora',
        description: 'Cotización del oro en vivo por gramo, quilate y moneda, con calculadora de joyas, gráficos, la cartera "Mi oro" y alertas de precio. Todo funciona en el dispositivo, sin backend.',
        storeUrl: _ouroPlay,
        appStoreUrl: _ouroAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Dólar Ya',
        description: 'Cotización del dólar en vivo frente a más de 150 monedas, con el dólar turista y la PTAX de Brasil, conversor con impuesto de tarjeta, gráficos y alertas de subida y bajada. Todo funciona en el dispositivo, sin backend.',
        appStoreUrl: _dolarAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Inflação Agora',
        description: 'Índices de inflación de Brasil (IPCA, IGP-M, INPC y otros), con gráficos, comparación entre índices, corrección de valores desde 1980, reajuste de alquiler y alertas de publicación. Sin backend y sin inicio de sesión.',
        appStoreUrl: _inflacaoAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Tesouro Direto Agora',
        description: 'Tasas y precios del Tesoro Directo de Brasil en vivo, con gráficos desde la emisión, comparación de títulos, cartera sin inicio de sesión con impuestos estimados y simulador frente a CDB y ahorro.',
        appStoreUrl: _tesouroAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Gasolina Agora',
        description: 'Mapa de gasolineras y precios de combustibles de Brasil con los datos abiertos de la ANP, leídos por la propia app, sin servidor intermedio. Gasolina, etanol y GNV, en portugués, inglés y español.',
        appStoreUrl: _gasolinaAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'IP Kit',
        description: 'Herramientas de Wi-Fi y red: consulta de IP, escáner de dispositivos de la red local, test de velocidad y ping.',
        storeUrl: _ipKitPlay,
        appStoreUrl: _ipKitAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Elecciones Brasil',
        description: 'Transparencia electoral con datos abiertos: resultados de las elecciones desde 1994 por estado y ciudad, candidatos, políticos y finanzas de campaña. Apps en Flutter servidas por una API en Go.',
        storeUrl: _eleicoesPlay,
        appStoreUrl: _eleicoesAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: '¿Puedo donar sangre?',
        description: 'Un cuestionario para saber si puedes donar sangre en Brasil, una pregunta a la vez, como en la evaluación de los bancos de sangre.',
        storeUrl: _doarSanguePlay,
        appStoreUrl: _doarSangueAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Desconecta',
        description: 'Bloqueador de apps para un detox digital: reglas por horario y por límite diario con el Tiempo de uso del iPhone, una pausa antes de abrir la app y sesiones de enfoque y Pomodoro.',
        appStoreUrl: _desconectaAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Banricard Multi',
        description: 'Aplicación de la tarjeta Banricard Multibeneficios: consulta de los saldos de las carteras de beneficios, extracto y compras realizadas, desbloqueo de la tarjeta, consulta y cambio de contraseña, bloqueo en caso de pérdida o robo y aprobación de la tarjeta virtual.',
        storeUrl: _banricardStoreUrl,
        appStoreUrl: _banricardAppStoreUrl,
        screenshot: _banricardShot,
      ),
      const AppProjectModel(
        name: 'CheckGo: Autoservicio para tarjetas private label',
        description: 'Aplicación de quiosco de autoservicio con pago de facturas por PIX y tarjeta de débito, consulta de saldo y límite de crédito, gestión de la tarjeta y de las cuotas, contratación de seguros, onboarding digital, cambio de contraseña y liquidación de deudas.',
      ),
      const AppProjectModel(
        name: 'MOAI: Autoservicio para tarjetas private label',
        description: 'Aplicación de quiosco de autoservicio con pago de facturas con tarjeta de débito, liquidación y renegociación de deudas, onboarding de clientes, reconocimiento facial y carrusel de imágenes promocionales para publicidad en la tienda. Amplió la autonomía del cliente, agilizó los servicios financieros y creó un canal adicional para campañas de marketing.',
        websiteUrl: _moaiArticleUrl,
        websiteLabel: 'Artículo',
      ),
      const AppProjectModel(
        name: 'MOAI: Autoservicio para pedidos de comida',
        description: 'Aplicación de quiosco de autoservicio para el comercio minorista, en la que el propio cliente navega por los productos, arma el pedido y concluye la compra mediante una interfaz táctil.',
        websiteUrl: _moaiArticleUrl,
        websiteLabel: 'Artículo',
      ),
      const AppProjectModel(
        name: 'Voluntário Conectado',
        description: 'Plataforma de tecnología social que conecta voluntarios con organizaciones sin fines de lucro, con backend en Spring Boot y aplicación multiplataforma en Flutter. Desarrollada en la asignatura de Aprendizaje Basado en Problemas (PBL) del Máster en Ingeniería de Software de CESAR School y registrada en el INPI, que garantiza la autoría mediante un hash criptográfico del código fuente.',
        websiteUrl: _voluntarioSiteUrl,
        websiteLabel: 'Sitio del proyecto',
      ),
    ];
  }

  /// Aplicativos em alemão
  List<AppProjectModel> _getGermanApps() {
    return [
      const AppProjectModel(
        name: 'Selic Agora',
        description: 'App zur Verfolgung des brasilianischen Leitzinses Selic, mit Verlaufsdiagramm, Auswahl des Zeitraums und einer Erklärung des Indikators, auf Basis von Daten der Zentralbank. Verfügbar auf Portugiesisch und Englisch.',
        storeUrl: _selicStoreUrl,
        appStoreUrl: _selicAppStoreUrl,
        privacyPolicyUrl: privacyPolicyUrl,
        screenshot: _selicShot,
      ),
      const AppProjectModel(
        name: 'FavTracker',
        description: 'Serien, Filme, Anime, Bücher, Spiele, Musik und Podcasts in einer Liste, mit Veröffentlichungskalender und Hinweis auf neue Folgen. Auf Handy, Tablet und im Browser, kostenlos und ohne Konto.',
        storeUrl: _favtrackerPlay,
        appStoreUrl: _favtrackerAppStore,
        websiteUrl: _favtrackerWeb,
        websiteLabel: 'favtracker.web.app',
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Gold Now',
        description: 'Goldpreis live pro Gramm, Karat und Währung, mit Schmuckrechner, Diagrammen, einem Depot "Mein Gold" und Preisalarmen. Alles läuft auf dem Gerät, ohne Backend.',
        storeUrl: _ouroPlay,
        appStoreUrl: _ouroAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Dollar Now',
        description: 'Dollarkurs live gegenüber mehr als 150 Währungen, mit brasilianischem Touristenkurs und PTAX, Umrechner mit Kartensteuer, Diagrammen und Alarmen bei Anstieg und Rückgang. Alles läuft auf dem Gerät, ohne Backend.',
        appStoreUrl: _dolarAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Inflação Agora',
        description: 'Brasiliens Inflationsindizes (IPCA, IGP-M, INPC und weitere), mit Diagrammen, Indexvergleich, Wertanpassung seit 1980, Mietanpassung und Hinweisen zu Veröffentlichungen. Ohne Backend und ohne Anmeldung.',
        appStoreUrl: _inflacaoAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Brazil Treasury Bonds',
        description: 'Zinsen und Preise der brasilianischen Staatsanleihen (Tesouro Direto) live, mit Diagrammen seit der Emission, Anleihevergleich, Depot ohne Anmeldung mit geschätzter Steuer und Simulator gegenüber Festgeld und Sparkonto.',
        appStoreUrl: _tesouroAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Brazil Gas Now',
        description: 'Karte der Tankstellen und Kraftstoffpreise Brasiliens aus den offenen Daten der ANP, direkt von der App gelesen, ohne Server dazwischen. Benzin, Ethanol und Erdgas, auf Portugiesisch, Englisch und Spanisch.',
        appStoreUrl: _gasolinaAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'IP Kit',
        description: 'WLAN- und Netzwerk-Tools: IP-Abfrage, Scanner für Geräte im lokalen Netzwerk, Geschwindigkeitstest und Ping.',
        storeUrl: _ipKitPlay,
        appStoreUrl: _ipKitAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Brazil Elections & Politicians',
        description: 'Wahltransparenz mit offenen Daten: Wahlergebnisse seit 1994 nach Bundesstaat und Stadt, Kandidaten, Politiker und Wahlkampffinanzen. Flutter-Apps mit einer API in Go.',
        storeUrl: _eleicoesPlay,
        appStoreUrl: _eleicoesAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Can I Donate Blood? Brazil',
        description: 'Ein Fragebogen, der zeigt, ob man in Brasilien Blut spenden darf, Frage für Frage wie bei der Voruntersuchung im Blutspendezentrum.',
        storeUrl: _doarSanguePlay,
        appStoreUrl: _doarSangueAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Desconecta',
        description: 'App-Blocker für digitales Detox: Regeln nach Uhrzeit und Tageslimit mit der Bildschirmzeit des iPhone, eine Pause vor dem Öffnen und Fokus- sowie Pomodoro-Sitzungen.',
        appStoreUrl: _desconectaAppStore,
        privacyPolicyUrl: privacyPolicyUrl,
      ),
      const AppProjectModel(
        name: 'Banricard Multi',
        description: 'App für die Banricard-Multi-Benefit-Karte: Guthaben der Benefit-Wallets, Kontoauszug und getätigte Einkäufe, Freischaltung der Karte, Abfrage und Änderung des Passworts, Sperrung bei Verlust oder Diebstahl sowie Freigabe der virtuellen Karte.',
        storeUrl: _banricardStoreUrl,
        appStoreUrl: _banricardAppStoreUrl,
        screenshot: _banricardShot,
      ),
      const AppProjectModel(
        name: 'CheckGo: Selbstbedienung für Private-Label-Kreditkarten',
        description: 'Selbstbedienungs-Kioskanwendung mit Rechnungszahlung per PIX und Debitkarte, Abfrage von Guthaben und Kreditlimit, Karten- und Ratenverwaltung, Versicherungsabschluss, digitalem Onboarding, Passwortänderung und Schuldentilgung.',
      ),
      const AppProjectModel(
        name: 'MOAI: Selbstbedienung für Private-Label-Kreditkarten',
        description: 'Selbstbedienungs-Kioskanwendung mit Rechnungszahlung per Debitkarte, Schuldentilgung und -umschuldung, Kunden-Onboarding, Gesichtserkennung und Karussell mit Werbebildern für die Filiale. Erhöhte die Eigenständigkeit der Kunden, beschleunigte die Finanzdienstleistungen und schuf einen weiteren Kanal für Marketingkampagnen.',
        websiteUrl: _moaiArticleUrl,
        websiteLabel: 'Artikel',
      ),
      const AppProjectModel(
        name: 'MOAI: Selbstbedienung für Essensbestellungen',
        description: 'Selbstbedienungs-Kioskanwendung für den Einzelhandel, bei der Kunden selbst durch die Produkte navigieren, ihre Bestellung zusammenstellen und den Kauf über eine Touchscreen-Oberfläche abschließen.',
        websiteUrl: _moaiArticleUrl,
        websiteLabel: 'Artikel',
      ),
      const AppProjectModel(
        name: 'Voluntário Conectado',
        description: 'Plattform für Sozialtechnologie, die Freiwillige mit gemeinnützigen Organisationen verbindet, mit einem Spring-Boot-Backend und einer plattformübergreifenden Flutter-Anwendung. Entwickelt im Rahmen des problembasierten Lernens (PBL) im Masterstudiengang Software Engineering der CESAR School und beim INPI registriert, das die Urheberschaft über einen kryptografischen Hash des Quellcodes sichert.',
        websiteUrl: _voluntarioSiteUrl,
        websiteLabel: 'Projektseite',
      ),
    ];
  }
}
