# ShiftDrop

Conversor local de documentos para Windows com menu radial. Ao arrastar um arquivo e manter **Ctrl**, o ShiftDrop apresenta os formatos de destino compatíveis. Ao soltar o arquivo sobre uma opção, a conversão continua em segundo plano, sem enviar documentos para sites ou para a nuvem.

## Como surgiu o ShiftDrop

O ShiftDrop nasceu de uma necessidade prática da faculdade e do trabalho: converter arquivos para PDF com frequência, principalmente documentos, planilhas, apresentações e imagens.

O processo comum tomava tempo. Era preciso abrir cada arquivo no programa correspondente e usar a opção “Salvar como”, ou enviar o documento para um site conversor. Além de ser repetitivo, usar sites nem sempre é a melhor opção quando o arquivo contém informações pessoais, acadêmicas ou profissionais.

A partir disso, cheguei a uma conclusão: eu não precisava criar um conversor do zero. Já existiam ferramentas maduras capazes de realizar as conversões localmente. O que faltava era uma forma rápida e simples de acioná-las diretamente na pasta onde o arquivo já estava.

Foi assim que surgiu a ideia do ShiftDrop: arrastar o arquivo, manter **Ctrl**, escolher o formato em um menu radial e deixar a conversão acontecer em segundo plano, sem abrir sites e sem enviar documentos para a nuvem.

## Como encontrei os três sistemas utilizados

Durante a pesquisa, procurei ferramentas que atendessem a quatro critérios:

- funcionassem localmente no Windows;
- pudessem ser executadas por linha de comando;
- fossem gratuitas e consolidadas;
- pudessem ser automatizadas pelo PowerShell.

Pesquisando separadamente por tipo de arquivo, encontrei três ferramentas que se complementavam:

- **LibreOffice:** responsável pelos documentos do pacote Office e formatos abertos, como DOCX, XLSX, PPTX, ODT, ODS e ODP. Ele pode converter esses arquivos em modo invisível, sem abrir a interface, principalmente para PDF.
- **Poppler:** responsável pelo caminho inverso envolvendo PDFs. Com ele, o ShiftDrop transforma páginas de PDF em imagens e extrai o texto do documento.
- **ImageMagick:** responsável pelas imagens, permitindo converter arquivos como JPG, PNG, WEBP e BMP, inclusive gerando PDF a partir de uma imagem.

Em vez de depender de um único programa para tudo, dividi o trabalho entre ferramentas especializadas. O ShiftDrop funciona como a camada que organiza essa experiência: identifica o arquivo, apresenta somente os destinos compatíveis, chama o conversor adequado e executa tudo em segundo plano.

O resultado foi uma ferramenta pensada para resolver um problema simples do meu dia a dia: **converter arquivos rapidamente, localmente e sem interromper o fluxo de trabalho ou estudo.**

## Como usar

1. Clique e comece a arrastar o arquivo com o botão esquerdo.
2. Somente depois que o arraste começar, mantenha **Ctrl** pressionado.
3. Solte o arquivo sobre o formato desejado.
4. O menu fecha imediatamente e a conversão continua em segundo plano.

O **Ctrl** foi escolhido porque o **Shift** pode selecionar um intervalo de arquivos no Explorador de Arquivos. Para não alternar a seleção, pressione **Ctrl** apenas depois de iniciar o arraste.

## Instalação

1. Encerre versões antigas do ShiftDrop na bandeja do sistema.
2. Extraia os arquivos em uma nova pasta.
3. Execute `Desbloquear_e_Iniciar.bat` uma vez.
4. Se necessário, execute `Instalar_Dependencias.bat` para instalar LibreOffice, Poppler e ImageMagick.
5. Depois, inicie pelo `Iniciar_ShiftDrop.vbs` ou pelo `Iniciar_ShiftDrop.bat`.
6. Não execute `ShiftDrop.ps1` diretamente.

## Tecnologias

- PowerShell
- Windows Forms
- LibreOffice
- Poppler
- ImageMagick

## Autor

Concebido, idealizado e desenvolvido por **Jean Lucca Machado da Silva**.

- Portfólio: https://jeanluccasilva.github.io/pitch-pessoal-main/
- GitHub: https://github.com/Jeanluccasilva
- LinkedIn: https://www.linkedin.com/in/jean-lucca-machado-da-silva-28a39a177/
