/// 페이지네이션 대상 모델이 구현해야 하는 인터페이스
/// 마지막 아이템의 id 를 다음 페이지 요청의 커서(after)로 사용한다.
///
///   class PostModel implements IModelWithId {
///     @override
///     final int id;   // int / String 모두 가능
///   }
abstract interface class IModelWithId {
  Object get id;
}
