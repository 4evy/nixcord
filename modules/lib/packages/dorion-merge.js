function merge(current, managed) {
  if (!managed || typeof managed !== 'object' || Array.isArray(managed)) return managed;
  const base = current && typeof current === 'object' && !Array.isArray(current) ? current : {};
  return {
    ...base,
    ...Object.fromEntries(
      Object.entries(managed).map(([key, value]) => [key, merge(base[key], value)]),
    ),
  };
}
