/// The museum asks every app to say who it is. Its image server answers 403
/// without this header, so image requests need it too.
const artApiHeaders = {'AIC-User-Agent': 'ArtPocket (student project)'};
