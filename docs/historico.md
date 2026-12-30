# 30 de dezembro de 2026

- Projeto criado em pasta isolada. Godot 4.8 estável no Linux, renderizador Compatibility. A lógica de turnos foi testada primeiro de forma isolada, seguindo a abordagem de desenvolvimento guiado por testes de Matt Pocock. Depois, a integração foi exercitada pela entrada do jogo.
- A primeira carga do medidor falhou por falta de Aquecedor. A dependência foi incorporada. A opção de antisserrilhamento incompatível com o renderizador foi removida.
- A primeira captura mostrou copas quadradas, excesso de névoa e sobreposição de aliados. Foram usados galhos secos, menor densidade e formação mais aberta. Na batalha, os rótulos foram afastados. O limite de tempo do teste defensivo foi ampliado para alcançar a derrota por dano reduzido.
- Teste de controles com eventos de teclado e mouse passou por deslocamento, encontro, enquadramento, troca de alvo, ataque, técnica, defesa, cura e reinício. A altura medida na projeção foi 0,19689 da tela.
- A partida automática venceu na terceira rodada. A posição no encontro e após a volta foi (-2,92703, 0, 1,133429) no ensaio com passo de 1/15 s. A travessia terminou em z menor que -10,65. O teste defensivo terminou com os três aliados sem vida.
- Vídeo produzido pelo Movie Maker do Godot no renderizador de software Mesa llvmpipe. Na revisão posterior foram ajustados o sentido do mago, a exibição da fila durante os impactos, detalhes da ponte, uma árvore da margem e os limites de movimento. As capturas finais são do projeto revisado.
- A validação em Windows, na GTX 1080 e em 1080p permanece pendente. Nenhuma medição de desempenho real é inferida da gravação.

## Aldeia após a chuva

- Revisados o vento, os bancos de névoa, a correnteza, os reflexos e os fachos de luz. Adicionados lajes irregulares, sangue, folhas secas, lápides, barris, afloramentos e pegadas.
- Godot 4.7.2, Compatibility. Importação, turnos, controles, demonstração com travessia da ponte e derrota concluídos. Capturas com OpenGL Mesa llvmpipe, sem medição de desempenho em GPU dedicada.
