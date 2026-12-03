/// Os 4 estados possíveis de uma tela de listagem.
/// A tela olha qual é o estado atual e desenha algo diferente para cada um.
abstract class ListaState<T> {}

class ListaCarregando<T> extends ListaState<T> {}

class ListaVazia<T> extends ListaState<T> {}

class ListaErro<T> extends ListaState<T> {
  final String mensagem;
  ListaErro(this.mensagem);
}

class ListaCarregada<T> extends ListaState<T> {
  final List<T> itens;
  ListaCarregada(this.itens);
}
