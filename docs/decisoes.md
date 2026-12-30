# Decisões e procedência

**Cena.** A lente ortográfica acompanha o grupo a 44 graus de inclinação e 39 de rotação lateral. O encontro guarda as posições e reorganiza as mesmas instâncias em uma clareira fixa. A câmera interpola para 30 graus e enquadra 9,65 unidades de altura. Um guerreiro com 1,90 unidade ocupa cerca de 19,7% da tela, antes da respiração. A fera é menor. A volta usa a mesma interpolação em sentido inverso.

**Acervo consultado.** [Biblioteca de jogos](https://github.com/andrepaparoach-coder/biblioteca-jogos), catálogo, licenças, oficinas, guia de adaptação, acervo medieval e a oficina gráfica em jogos/fronteira/.claude/skills/oficina-grafica. A revisão usou capturas do mesmo percurso para comparar enquadramento, luz e legibilidade.

**Recursos copiados da biblioteca** a partir de jogos/fronteira/

- modelos/ruinas.glb fornece entulho, paredes baixas e muros quebrados. modelos/arvore0.glb fornece o tronco ramificado e modelos/capim.glb fornece tufos. Os modelos têm novos materiais. A copa original exigia uma textura de recorte e foi omitida para manter as árvores secas.
- addons/oficina_clima/raios.gdshader e trechos de comum.gdshaderinc foram adaptados em oficina/ para luz entre galhos e ruído. A bruma volumétrica original foi substituída por planos de névoa com ruído animado para o renderizador Compatibility.
- addons/oficina_desempenho/medidor.gd e aquecedor.gd estão em oficina/. O medidor é acionado por F3. O aquecedor fornece a consulta de compilação, sem ativar tela de carregamento. As malhas repetidas são reunidas por material com MultiMesh.
- A ponte disponível era de madeira e ferro. A ponte de pedra, casas de enxaimel danificadas, rio, poças, vento, magias, iluminação e interface foram construídos para esta prova. A leitura de casa.glb e viajante.glb não entregou binários utilizáveis. Não há gastos com geração, serviços remotos em tempo de jogo ou arquivos Mixamo.
- Os três heróis vêm de 748972 e os dois adversários de 748974, pinturas do Gemini anexadas pelo usuário. A imagem de exploração 748973 orientou o cenário. As quatro capturas de Broken Ranks serviram apenas para estudar câmera e escala. Nenhum arquivo desse jogo foi incluído. Manter o projeto privado e revisar permissões antes de distribuir.

**Limites.** Os atores são recortes HD em malhas voltadas à câmera. Há balanço de tecido, respiração, passos, inclinação, deslocamento e reação, com uma vista por figura e espelhamento. Faltam ciclos esqueléticos multidirecionais, articulação detalhada de mãos e armas e acabamento nas silhuetas. A flecha dupla aplica um golpe agregado. A IA alterna alvos. Limites de passagem são geométricos e os seguidores podem atravessar elementos decorativos. Casas não possuem interiores. Não há áudio, campanha ou persistência.

## Revisão da aldeia

A câmera mantém a distância original. As capturas enviadas de Broken Ranks orientaram o contraste entre o centro da luta e as margens, a pedra gasta e o fundo em camadas. Os vídeos de abertura do site oficial serviram de referência de cor. Nenhum recurso desses vídeos foi incorporado.

Uma câmera ortográfica espelhada renderiza a arquitetura, as árvores e as lanternas em 512 × 288. O rio compensa a diferença de altura nas coordenadas da textura. O reflexo é aproximado, sem atores, recorte preciso das margens ou simulação de fluidos. A segunda renderização acrescenta custo ao quadro. A passagem das nuvens é sugerida por variações de luz no terreno. Os três heróis deixam até 60 marcas ao explorar, que desaparecem em 23 segundos. As marcas são planas e podem ficar parcialmente cobertas pelas pedras.
