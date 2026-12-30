# Vale do Luto

Protótipo independente para PC em português. Um encontro com dois inimigos e três aliados. A exploração e o combate usam a mesma cena 3D.

## Abrir

1. Extraia o ZIP para uma pasta. Mantenha a pasta arte e os demais arquivos juntos.
2. No Godot 4.8 padrão, escolha **Importar**, selecione **project.godot** e aguarde a primeira importação dos modelos.
3. Pressione **F5**. Não é necessário habilitar plugins, abrir os jogos de origem ou usar internet.

## Jogar

- Mova-se com **WASD** ou as setas. Para iniciar rapidamente, segure **W + D** até a câmera girar. A patrulha anda perto da margem.
- **Tab** alterna o alvo marcado em vermelho. Também é possível clicar no inimigo. A marca dourada indica quem age. A fila superior mostra as ações restantes da rodada.
- Use o mouse nos botões ou as teclas da fileira superior. **1** ataca. **2** gasta 10 PM para usar a técnica da classe. **3** reduz o dano recebido até a próxima ação e recupera 5 PM. **4** usa uma das duas poções para curar até 45 PV do próprio personagem. Com vida cheia, o item não é consumido.
- Experimente concentrar os ataques na fera e usar a lança de gelo quando chegar a vez do mago.
- Após a vitória, atravesse a ponte de pedra até a outra margem. **R** reinicia a demonstração, inclusive após a derrota. A cena não salva progresso.
- **F3** registra uma amostra de 240 quadros na saída do Godot. Para testar 1080p, ajuste a janela para 1920 × 1080 e confira o tamanho real. Compare exploração, giro e magia na máquina desejada, sem gravador ou passo fixo. O medidor depende do suporte do driver para tempos de GPU.

## Reproduzir testes

Na pasta do projeto, com o executável Godot no PATH, rode uma linha por vez. A primeira prepara o cache.

```sh
godot --headless --import
godot --headless -s teste.gd
godot --headless --fixed-fps 30 -s teste_controles.gd
godot --headless --fixed-fps 15 -- demo
godot --headless --fixed-fps 15 -- perda
```

Para assistir sem controlar, rode `godot --fixed-fps 30 -- demo`. Para gravar use `godot --write-movie partida.avi --fixed-fps 15 -- demo`. O modo de gravação calcula cada quadro e não mede desempenho em tempo real. A opção `-- demo fotos` com `--fixed-fps 5` salva quadros PNG selecionados em user://. No editor, abra a pasta de dados do usuário para encontrá-los.

## Cópia privada

O projeto já inclui todos os recursos utilizados. Não suba a pasta .godot. O arquivo Git bundle fornecido separadamente contém o histórico local da mesma versão. Se quiser restaurá-lo, use `git clone ValeDoLuto.bundle ValeDoLuto`. A restauração dispensa o ZIP.

Em um computador com Git e GitHub CLI autenticado na conta andrepaparoach-coder, dentro do clone, remova apenas a referência local da cópia com `git remote rename origin arquivo-local` e execute `gh repo create andrepaparoach-coder/vale-do-luto --private --source=. --remote=origin --push` apenas se o destino ainda não existir. O comando cria um repositório privado e envia o commit. Não use um projeto de origem como destino.

Veja docs/decisoes.md para as fontes e limitações e docs/historico.md para os testes.
