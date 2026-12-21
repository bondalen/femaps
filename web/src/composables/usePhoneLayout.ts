import { computed } from 'vue';
import { useQuasar } from 'quasar';

/** Телефон: узкий портрет или низкий альбом. */
export function usePhoneLayout() {
  const $q = useQuasar();
  return computed(
    () => $q.screen.lt.sm || ($q.screen.width < 900 && $q.screen.height < 500)
  );
}
