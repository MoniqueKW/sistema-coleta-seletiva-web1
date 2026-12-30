package br.com.brumon.siscoletaseletiva.service;

import br.com.brumon.siscoletaseletiva.dto.request.AlterarSituacaoPontoRequestDTO;
import br.com.brumon.siscoletaseletiva.exception.RegraNegocioException;
import br.com.brumon.siscoletaseletiva.model.entity.*;
import br.com.brumon.siscoletaseletiva.model.enums.SituacaoPonto;
import br.com.brumon.siscoletaseletiva.repository.*;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.mockito.junit.jupiter.MockitoSettings;
import org.mockito.quality.Strictness;

import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

// RN03 e RN05
@ExtendWith(MockitoExtension.class)
@MockitoSettings(strictness = Strictness.LENIENT)
class ExclusaoEInativacaoTest {

    @Mock MoradorRepository repMorador;
    @Mock SolicitacaoRepository repSolicitacao;
    @Mock EnderecoRepository repEndereco;
    @Mock UsuarioRepository repUsuario;
    @Mock PontoColetaRepository repPonto;
    @Mock MaterialRepository repMaterial;
    @Mock MaterialAceitoRepository repMaterialAceito;
    @Mock ItemSolicitacaoRepository repItem;

    @InjectMocks MoradorService moradorService;
    @InjectMocks PontoColetaService pontoService;
    @InjectMocks MaterialAceitoService materialAceitoService;
    @InjectMocks MaterialService materialService;

    @Test
    void naoExcluiMoradorComSolicitacao() {
        when(repMorador.findById(1)).thenReturn(Optional.of(Morador.builder().id(1).build()));
        when(repSolicitacao.existsByMorador_Id(1)).thenReturn(true);

        assertThrows(RegraNegocioException.class, () -> moradorService.deleteById(1));
        verify(repMorador, never()).delete(any(Morador.class));
    }

    @Test
    void naoExcluiMaterialUsadoEmSolicitacao() {
        when(repMaterial.findById(4)).thenReturn(Optional.of(Material.builder().id(4).build()));
        when(repItem.existsByMaterial_Id(4)).thenReturn(true);

        assertThrows(RegraNegocioException.class, () -> materialService.deleteById(4));
        verify(repMaterial, never()).delete(any(Material.class));
    }

    @Test
    void naoInativaPontoComSolicitacaoAberta() {
        when(repPonto.findById(2)).thenReturn(Optional.of(PontoColeta.builder().id(2).build()));
        when(repSolicitacao.existsByPontoColeta_IdAndSituacaoIn(eq(2), anyList())).thenReturn(true);

        var dto = new AlterarSituacaoPontoRequestDTO(SituacaoPonto.INATIVO);
        assertThrows(RegraNegocioException.class, () -> pontoService.alterarSituacao(2, dto));
        verify(repPonto, never()).save(any());
    }

    @Test
    void naoRemoveVinculoDeMaterialEmUso() {
        when(repMaterialAceito.findById(any())).thenReturn(Optional.of(new MaterialAceito()));
        when(repItem.existsBySolicitacao_PontoColeta_IdAndSolicitacao_SituacaoInAndMaterial_Id(
                eq(2), anyList(), eq(4))).thenReturn(true);

        assertThrows(RegraNegocioException.class, () -> materialAceitoService.deleteAssociacao(2, 4));
        verify(repMaterialAceito, never()).delete(any(MaterialAceito.class));
    }
}
