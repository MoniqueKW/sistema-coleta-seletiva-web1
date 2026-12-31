package br.com.brumon.siscoletaseletiva.service;

import br.com.brumon.siscoletaseletiva.dto.request.ItemSolicitacaoRequestDTO;
import br.com.brumon.siscoletaseletiva.dto.request.SolicitacaoRequestDTO;
import br.com.brumon.siscoletaseletiva.model.entity.*;
import br.com.brumon.siscoletaseletiva.repository.*;
import br.com.brumon.siscoletaseletiva.specification.SolicitacaoSpecification;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.data.domain.Pageable;
import org.springframework.test.context.bean.override.mockito.MockitoSpyBean;

import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.doThrow;

//Usa o PostgreSQL configurado no application.properties.
//Sem @Transactional de propósito: o rollback testado é o do próprio serviço.
@SpringBootTest
class SolicitacaoIntegracaoTest {

    @Autowired SolicitacaoService service;
    @Autowired SolicitacaoRepository repSolicitacao;
    @Autowired ItemSolicitacaoRepository repItem;
    @Autowired HistoricoRepository repHistorico;
    @Autowired MoradorRepository repMorador;
    @Autowired EnderecoRepository repEndereco;
    @Autowired PontoColetaRepository repPonto;
    @Autowired MaterialRepository repMaterial;
    @Autowired MaterialAceitoRepository repAceito;
    @MockitoSpyBean HistoricoService historico;

    Morador morador;
    Endereco endereco;
    PontoColeta ponto;
    Material material;
    MaterialAceito aceito;

    @BeforeEach
    void criarDados() {
        String sufixo = UUID.randomUUID().toString().substring(0, 8);
        morador = repMorador.save(Morador.builder()
                .nome("Morador Teste").email(sufixo + "@teste.com").build());
        endereco = repEndereco.save(Endereco.builder().morador(morador)
                .logradouro("Rua A").numero("1").bairro("Centro")
                .municipio("Lagarto").uf("SE").cep("49400000").build());
        ponto = repPonto.save(PontoColeta.builder().nome("Ponto " + sufixo)
                .logradouro("Rua B").numero("2").bairro("Centro")
                .municipio("Lagarto").uf("SE").cep("49400000")
                .recolhimentoDomiciliar(true).build());
        material = repMaterial.save(Material.builder()
                .nome("Material " + sufixo).unidade("kg").build());
        aceito = repAceito.save(MaterialAceito.builder()
                .id(new MaterialAceitoId(ponto.getId(), material.getId()))
                .pontoColeta(ponto).material(material).build());
    }

    @AfterEach
    void limparDados() {
        for (Solicitacao s : solicitacoesDoMorador()) {
            repHistorico.deleteAll(repHistorico
                    .findBySolicitacao_IdOrderByDataAsc(s.getId(), Pageable.unpaged()));
            repItem.deleteAll(repItem.findBySolicitacao_Id(s.getId()));
            repSolicitacao.deleteById(s.getId());
        }
        repAceito.deleteById(aceito.getId());
        repMaterial.deleteById(material.getId());
        repPonto.deleteById(ponto.getId());
        repEndereco.deleteById(endereco.getId());
        repMorador.deleteById(morador.getId());
    }

    private List<Solicitacao> solicitacoesDoMorador() {
        return repSolicitacao.findAll(SolicitacaoSpecification.comMorador(morador.getId()));
    }

    private SolicitacaoRequestDTO pedido() {
        return new SolicitacaoRequestDTO(morador.getId(), ponto.getId(), endereco.getId(), null,
                List.of(new ItemSolicitacaoRequestDTO(material.getId(), new BigDecimal("2.5"))));
    }

    @Test
    void criaSolicitacaoComItensEHistorico() {
        var criada = service.salvarSolicitacao(pedido(), null);

        assertEquals(1, repItem.findBySolicitacao_Id(criada.id()).size());
        assertEquals(1, repHistorico
                .findBySolicitacao_IdOrderByDataAsc(criada.id(), Pageable.unpaged())
                .getTotalElements());
    }

    @Test
    void falhaNoHistoricoDesfazTudo() {
        long itensAntes = repItem.count();
        doThrow(new RuntimeException("falha simulada")).when(historico)
                .registrarHistorico(any(), any(), any(), any(), any(), any());

        assertThrows(RuntimeException.class, () -> service.salvarSolicitacao(pedido(), null));

        assertTrue(solicitacoesDoMorador().isEmpty());
        assertEquals(itensAntes, repItem.count());
    }
}
