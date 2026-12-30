package br.com.brumon.siscoletaseletiva.service;

import br.com.brumon.siscoletaseletiva.dto.request.*;
import br.com.brumon.siscoletaseletiva.exception.ConflitoConcorrenciaException;
import br.com.brumon.siscoletaseletiva.exception.RegraNegocioException;
import br.com.brumon.siscoletaseletiva.model.entity.*;
import br.com.brumon.siscoletaseletiva.model.enums.SituacaoMaterial;
import br.com.brumon.siscoletaseletiva.model.enums.SituacaoPonto;
import br.com.brumon.siscoletaseletiva.model.enums.SituacaoSolicitacao;
import br.com.brumon.siscoletaseletiva.repository.*;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.mockito.junit.jupiter.MockitoSettings;
import org.mockito.quality.Strictness;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@MockitoSettings(strictness = Strictness.LENIENT)
class SolicitacaoServiceTest {

    @Mock SolicitacaoRepository rep;
    @Mock ItemSolicitacaoRepository repItem;
    @Mock HistoricoService historico;
    @Mock MoradorRepository repMorador;
    @Mock PontoColetaRepository repPonto;
    @Mock MaterialRepository repMaterial;
    @Mock OperadorRepository repOperador;
    @Mock MaterialAceitoRepository repMaterialAceito;
    @Mock EnderecoRepository repEndereco;
    @Mock EntityManager entityManager;
    @InjectMocks SolicitacaoService service;

    private final Morador morador = Morador.builder().id(1).build();
    private final PontoColeta ponto = PontoColeta.builder().id(2).recolhimentoDomiciliar(true).build();
    private final Endereco endereco = Endereco.builder().id(3).morador(morador).logradouro("Rua A").build();
    private final Material material = Material.builder().id(4).nome("Papel").unidade("kg").build();
    private final MaterialAceito aceito = MaterialAceito.builder()
            .pontoColeta(ponto).material(material).limiteOpcional(new BigDecimal("10")).build();
    private final Operador operador = Operador.builder().id(5).pontoColeta(ponto).build();

    @BeforeEach
    void preparar() {
        when(repMorador.findById(1)).thenReturn(Optional.of(morador));
        when(repPonto.findById(2)).thenReturn(Optional.of(ponto));
        when(repEndereco.findById(3)).thenReturn(Optional.of(endereco));
        when(repMaterial.findById(4)).thenReturn(Optional.of(material));
        when(repMaterialAceito.findById(any())).thenReturn(Optional.of(aceito));
        when(repOperador.findById(5)).thenReturn(Optional.of(operador));
        when(rep.save(any())).thenAnswer(chamada -> {
            Solicitacao s = chamada.getArgument(0);
            s.setId(100);
            return s;
        });
        when(rep.saveAndFlush(any())).thenAnswer(chamada -> chamada.getArgument(0));
    }

    private ItemSolicitacaoRequestDTO item(String quantidade) {
        return new ItemSolicitacaoRequestDTO(4, new BigDecimal(quantidade));
    }

    private SolicitacaoRequestDTO pedido(ItemSolicitacaoRequestDTO... itens) {
        return new SolicitacaoRequestDTO(1, 2, 3, null, List.of(itens));
    }

    private void criacaoRecusada(ItemSolicitacaoRequestDTO... itens) {
        assertThrows(RegraNegocioException.class, () -> service.salvarSolicitacao(pedido(itens), null));
        verify(rep, never()).save(any());
    }

    private Solicitacao existente(SituacaoSolicitacao situacao) {
        Solicitacao s = Solicitacao.builder().id(100).morador(morador).pontoColeta(ponto)
                .situacao(situacao).versao(1).build();
        s.getItens().add(ItemSolicitacao.builder().solicitacao(s).material(material)
                .copiaUnidade("kg").qtdEstimada(BigDecimal.ONE).build());
        when(rep.findById(100)).thenReturn(Optional.of(s));
        when(repItem.findBySolicitacao_IdAndMaterial_Id(100, 4)).thenReturn(Optional.of(s.getItens().get(0)));
        return s;
    }

    @Test
    void criaComoSolicitadaCopiandoDadosERegistraHistorico() {
        var resposta = service.salvarSolicitacao(pedido(item("2")), null);

        assertEquals(SituacaoSolicitacao.SOLICITADA, resposta.situacao());
        assertEquals("Rua A", resposta.copiaLogradouro());
        assertEquals("kg", resposta.itens().get(0).copiaUnidade());
        verify(historico).registrarHistorico(eq(100), isNull(), eq("SOLICITADA"), isNull(), anyString(), isNull());
    }

    // RN01
    @Test
    void recusaPontoInativo() {
        ponto.setSituacao(SituacaoPonto.INATIVO);
        criacaoRecusada(item("2"));
    }

    @Test
    void recusaPontoSemRecolhimentoDomiciliar() {
        ponto.setRecolhimentoDomiciliar(false);
        criacaoRecusada(item("2"));
    }

    @Test
    void recusaMaterialInativo() {
        material.setSituacao(SituacaoMaterial.INATIVO);
        criacaoRecusada(item("2"));
    }

    @Test
    void recusaMaterialNaoAceitoPeloPonto() {
        when(repMaterialAceito.findById(any())).thenReturn(Optional.empty());
        criacaoRecusada(item("2"));
    }

    @Test
    void recusaAcimaDoLimite() {
        criacaoRecusada(item("10.5"));
    }

    @Test
    void recusaMaterialRepetido() {
        criacaoRecusada(item("1"), item("2"));
    }

    // RN02
    @Test
    void recusaQuantidadeZero() {
        criacaoRecusada(item("0"));
    }

    @Test
    void recusaPecaQuebrada() {
        material.setUnidade("un");
        criacaoRecusada(item("2.5"));
    }

    // RN04
    @Test
    void naoEditaDepoisDeAgendada() {
        existente(SituacaoSolicitacao.AGENDADA);
        var dto = new SolicitacaoUpdateRequestDTO(null, null, "nova", 1, null);
        assertThrows(RegraNegocioException.class, () -> service.atualizarSolicitacao(100, null, dto));
    }

    // RN06
    @Test
    void recusaVersaoDesatualizada() {
        existente(SituacaoSolicitacao.SOLICITADA);
        var dto = new SolicitacaoUpdateRequestDTO(null, null, "nova", 0, null);
        assertThrows(ConflitoConcorrenciaException.class, () -> service.atualizarSolicitacao(100, null, dto));
    }

    // Transições de situação
    @Test
    void agendaSolicitacaoComDataFutura() {
        existente(SituacaoSolicitacao.SOLICITADA);
        var dto = new AgendamentoRequestDTO(OffsetDateTime.now().plusDays(1));

        assertEquals(SituacaoSolicitacao.AGENDADA, service.agendarSolicitacao(100, dto, 5).situacao());
        verify(historico).registrarHistorico(eq(100), eq("SOLICITADA"), eq("AGENDADA"), eq(5), anyString(), isNull());
    }

    @Test
    void recusaAgendamentoNoPassado() {
        existente(SituacaoSolicitacao.SOLICITADA);
        var dto = new AgendamentoRequestDTO(OffsetDateTime.now().minusDays(1));
        assertThrows(RegraNegocioException.class, () -> service.agendarSolicitacao(100, dto, 5));
    }

    @Test
    void operadorDeOutroPontoNaoAtende() {
        existente(SituacaoSolicitacao.AGENDADA);
        operador.setPontoColeta(PontoColeta.builder().id(9).build());
        assertThrows(RegraNegocioException.class, () -> service.iniciarRecolhimento(100, 5));
    }

    @Test
    void naoIniciaSemAgendar() {
        existente(SituacaoSolicitacao.SOLICITADA);
        assertThrows(RegraNegocioException.class, () -> service.iniciarRecolhimento(100, 5));
    }

    @Test
    void cancelamentoExigeMotivo() {
        existente(SituacaoSolicitacao.SOLICITADA);
        assertThrows(RegraNegocioException.class, () -> service.cancelarSolicitacao(100, " ", null));
    }

    @Test
    void naoCancelaDepoisDeConcluida() {
        existente(SituacaoSolicitacao.CONCLUIDA);
        assertThrows(RegraNegocioException.class, () -> service.cancelarSolicitacao(100, "motivo", null));
    }

    @Test
    void conclusaoExigeAlgumaQuantidadePositiva() {
        existente(SituacaoSolicitacao.EM_RECOLHIMENTO);
        var dto = new ConclusaoRequestDTO(new ArrayList<>(List.of(new ItemConclusaoRequestDTO(4, BigDecimal.ZERO))));
        assertThrows(RegraNegocioException.class, () -> service.concluirSolicitacao(100, dto, 5));
    }

    @Test
    void concluiComQuantidadeEfetiva() {
        existente(SituacaoSolicitacao.EM_RECOLHIMENTO);
        var dto = new ConclusaoRequestDTO(List.of(new ItemConclusaoRequestDTO(4, new BigDecimal("1.5"))));

        var resposta = service.concluirSolicitacao(100, dto, 5);

        assertEquals(SituacaoSolicitacao.CONCLUIDA, resposta.situacao());
        assertNotNull(resposta.dataConclusao());
    }
}
