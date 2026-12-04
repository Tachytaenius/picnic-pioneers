vec3 SHAPE_DENSITY_SAMPLE_TYPE(vec3 samplePosition, vec3 samplePositionTrueRatio) {
	float fadeout = max(0.0, 1.0 - length(samplePosition));

	float noise[] = float[](
		VALUE_NOISE(1, samplePositionTrueRatio),
		VALUE_NOISE(2, samplePositionTrueRatio),
		VALUE_NOISE(3, samplePositionTrueRatio),
		VALUE_NOISE(4, samplePositionTrueRatio) // The main nebula noise
	);
	
	float density = (3.0 * noise[0] + 2.0 * noise[0] + 1.0 * noise[0]) / 6.0; // Divide by total weights for a weighted average
	density *= 2.0; // Double to keep 1 as the average instead of 0.5

	vec3 nebulaColour = vec3(
		VALUE_NOISE(5, samplePositionTrueRatio),
		VALUE_NOISE(6, samplePositionTrueRatio),
		VALUE_NOISE(7, samplePositionTrueRatio)
	);
	float nebulaDensity = pow(noise[3], PARAM(nebulaExponent));
	nebulaDensity = max(0.0, nebulaDensity - PARAM(nebulaThreshold)) /  (1.0 - PARAM(nebulaThreshold));
	nebulaDensity *= PARAM(nebulaMultiplier);
	vec3 nebula = nebulaDensity * nebulaColour;

	return fadeout * density + nebula;
}
