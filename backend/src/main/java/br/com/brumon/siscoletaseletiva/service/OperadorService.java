package br.com.brumon.siscoletaseletiva.service;

import br.com.brumon.siscoletaseletiva.repository.UsuarioRepository;
import br.com.brumon.siscoletaseletiva.dto.request.OperadorRequestDTO;
import br.com.brumon.siscoletaseletiva.dto.response.OperadorResponseDTO;
import br.com.brumon.siscoletaseletiva.model.entity.Operador;
import br.com.brumon.siscoletaseletiva.model.entity.PontoColeta;
import br.com.brumon.siscoletaseletiva.exception.RecursoDuplicadoException;
import br.com.brumon.siscoletaseletiva.exception.RecursoNaoEncontradoException;
import br.com.brumon.siscoletaseletiva.exception.RegraNegocioException;
import br.com.brumon.siscoletaseletiva.repository.HistoricoRepository;
import br.com.brumon.siscoletaseletiva.repository.OperadorRepository;
import br.com.brumon.siscoletaseletiva.repository.PontoColetaRepository;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;

@Service
public class OperadorService {
    private final OperadorRepository rep;
    private final PontoColetaRepository pontoRep;
    private final HistoricoRepository historicoRep;

    private final UsuarioRepository usuarioRep;

    public OperadorService(OperadorRepository rep, PontoColetaRepository pontoRep, HistoricoRepository historicoRep, UsuarioRepository usuarioRep) {
        this.usuarioRep = usuarioRep;
        this.rep = rep;
        this.pontoRep = pontoRep;
        this.historicoRep = historicoRep;
    }

    @Transactional(readOnly = true)
    public Page<OperadorResponseDTO> listar(Integer idPonto, String nome, Pageable pageable) {
        boolean temPonto = idPonto != null;
        boolean temNome = nome != null && !nome.isBlank();
        if (temPonto && temNome) {
            return rep.findByPontoColeta_IdAndNomeContainingIgnoreCase(idPonto, nome, pageable)
                    .map(this::converterParaDTO);
        }
        if (temPonto) {
            return rep.findByPontoColeta_Id(idPonto, pageable)
                    .map(this::converterParaDTO);
        }
        if (temNome) {
            return rep.findByNomeContainingIgnoreCase(nome, pageable)
                    .map(this::converterParaDTO);
        }
        return rep.findAll(pageable).map(this::converterParaDTO);
    }

    @Transactional(readOnly = true)
    public OperadorResponseDTO findById(Integer id) {
        Operador operador = rep.findById(id).orElseThrow(() -> new RecursoNaoEncontradoException("Operador não " +
                "encontrado"));
        return converterParaDTO(operador);
    }

    @Transactional(readOnly = true)
    public OperadorResponseDTO findByEmail(String email) {
        Operador operador = rep.findByEmail(email.trim().toLowerCase())
                .orElseThrow(() -> new RecursoNaoEncontradoException("Operador não encontrado"));
        return converterParaDTO(operador);
    }

    @Transactional
    public OperadorResponseDTO salvarOperador(Integer idPonto, OperadorRequestDTO dto) {
        //deixa o email recebido em caixa baixa para evitar duplicidade de emails com letras maiusculas e minusculas
        String emailPadrao = dto.email().trim().toLowerCase();
        if (rep.existsByEmail(emailPadrao)) {
            throw new RecursoDuplicadoException("Já existe um operador cadastrado com este e-mail.");
        }
        PontoColeta ponto = pontoRep.findById(idPonto)
                .orElseThrow(() -> new RecursoNaoEncontradoException("Ponto de coleta não encontrado"));
        Operador operador = rep.save(Operador.builder()
                .pontoColeta(ponto)
                .nome(dto.nome())
                .email(emailPadrao)
                .build());
        return converterParaDTO(operador);
    }

    @Transactional
    public OperadorResponseDTO atualizarOperador(Integer idPonto, Integer id, OperadorRequestDTO dto) {
        Operador operador = rep.findById(id)
                .orElseThrow(() -> new RecursoNaoEncontradoException("Operador não encontrado"));
        String emailPadrao = dto.email().trim().toLowerCase();
        if (rep.existsByEmail(emailPadrao) && !operador.getEmail().equals(emailPadrao)) {
            throw new RecursoDuplicadoException("Já existe um operador cadastrado com este e-mail.");
        }
        PontoColeta ponto = pontoRep.findById(idPonto)
                .orElseThrow(() -> new RecursoNaoEncontradoException("Ponto de coleta não encontrado"));
        // o login usa o e-mail da conta, que precisa acompanhar o do cadastro
        usuarioRep.findByOperador_Id(id).ifPresent(conta -> {
            if (!conta.getEmail().equalsIgnoreCase(emailPadrao)
                    && usuarioRep.existsByEmailIgnoreCase(emailPadrao)) {
                throw new RecursoDuplicadoException("Já existe uma conta com este e-mail.");
            }
            conta.setEmail(emailPadrao);
        });
        operador.setPontoColeta(ponto);
        operador.setNome(dto.nome());
        operador.setEmail(emailPadrao);
        Operador atualizado = rep.save(operador);
        return converterParaDTO(atualizado);
    }

    //Todo operador está sempre vinculado a um ponto de coleta como estabelecido na entidade.
    @Transactional
    public void deleteById(Integer id) {
        Operador operador = rep.findById(id)
                .orElseThrow(() -> new RecursoNaoEncontradoException(
                        "Operador não encontrado."
                ));

        if (historicoRep.existsByOperador_Id(id)) {
            throw new RegraNegocioException(
                    "Não é possível excluir o operador, pois ele possui registros vinculados no histórico de solicitações."
            );
        }
        usuarioRep.deleteByOperador_Id(id);
        rep.delete(operador);
    }

    public OperadorResponseDTO converterParaDTO(Operador operador) {
        return new OperadorResponseDTO(
                operador.getId(),
                operador.getPontoColeta().getId(),
                operador.getNome(),
                operador.getEmail()
        );
    }
}
