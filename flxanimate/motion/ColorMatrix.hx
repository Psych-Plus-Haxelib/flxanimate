package flxanimate.motion;
/**
 * The ColorMatrix class calculates and stores color matrixes based on given values.
 * This class extends the DynamicMatrix class and also supports the ColorMatrixFilter class.
 * @see flxanimate.motion.DynamicMatrix
 * @see [flash.filters.ColorMatrixFilter](https://help.adobe.com/en_US/FlashPlatform/reference/actionscript/3/flash/filters/ColorMatrixFilter.html)
 */
class ColorMatrix extends DynamicMatrix
{
	static inline var LUM_R = 0.3086;
	static inline var LUM_G = 0.6094;
	static inline var LUM_B = 0.0820;

	/**
	 * Calculates and stores color matrixes based on given values.
	 * @see DynamicMatrix
	 */
	public function new()
	{
		super(5, 5);
		loadIdentity();
	}
	/**
	 * Calculates and stores a brightness matrix based on the given value.
	 * @param value 0-255
	 */
	public function setBrightnessMatrix(value:Float)
	{
		if (m_matrix == null) return;

		m_matrix[0][4] = value;
		m_matrix[1][4] = value;
		m_matrix[2][4] = value;
	}
	/**
	 * Calculates and stores a contrast matrix based on the given value.
	 * @param value 0 - 255
	 */
	public function setContrastMatrix(value:Float)
	{
		if (m_matrix == null) return;

		var brightness = 0.5 * (127.0 - value);
		value /= 127;

		m_matrix[0][0] = value;
		m_matrix[1][1] = value;
		m_matrix[2][2] = value;

		setBrightnessMatrix(brightness);
	}
	/**
	 * Calculates and stores a saturation matrix based on the given value.
	 * @param value 0-255
	 */
	public function setSaturationMatrix(value:Float)
	{
		if (m_matrix == null) return;

		loadIdentity();

		var subVal = 1.0 - value;

		var mulVal = subVal * LUM_R;
		m_matrix[0][0] = mulVal + value;
		m_matrix[1][0] = mulVal;
		m_matrix[2][0] = mulVal;

		mulVal = subVal * LUM_G;
		m_matrix[0][1] = mulVal;
		m_matrix[1][1] = mulVal + value;
		m_matrix[2][1] = mulVal;

		mulVal = subVal * LUM_B;
		m_matrix[0][2] = mulVal;
		m_matrix[1][2] = mulVal;
		m_matrix[2][2] = mulVal + value;
	}
	// SVG implementation of Hue Rotation
	// See https://www.w3.org/TR/filter-effects/#feColorMatrixElement

	/*

		W3C® SOFTWARE NOTICE AND LICENSE
		https://www.w3.org/copyright/software-license-2023/

		This work (and included software, documentation such as READMEs, or other related items) is being provided by the copyright holders under the following license. By obtaining and/or copying this work, you (the licensee) agree that you have read, understood, and will comply with the following terms and conditions.

		Permission to copy, modify, and distribute this work, with or without modification, for any purpose and without fee or royalty is hereby granted, provided that you include the following on ALL copies of the work or portions thereof, including modifications:

			1. The full text of this NOTICE in a location viewable to users of the redistributed or derivative work.
			2. Any pre-existing intellectual property disclaimers, notices, or terms and conditions. If none exist, the [W3C software and document short notice](https://www.w3.org/Consortium/Legal/2023/copyright-software-short-notice.html) should be included.
			3. Notice of any changes or modifications, through a copyright statement on the new code or document such as "This software or document includes material copied from or derived from [title and URI of the W3C document]. Copyright © 2023 [World Wide Web Consortium](https://www.w3.org). https://www.w3.org/copyright/software-license-2023/"

		THIS WORK IS PROVIDED "AS IS," AND COPYRIGHT HOLDERS MAKE NO REPRESENTATIONS OR WARRANTIES, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO, WARRANTIES OF MERCHANTABILITY OR FITNESS FOR ANY PARTICULAR PURPOSE OR THAT THE USE OF THE SOFTWARE OR DOCUMENT WILL NOT INFRINGE ANY THIRD PARTY PATENTS, COPYRIGHTS, TRADEMARKS OR OTHER RIGHTS.

		COPYRIGHT HOLDERS WILL NOT BE LIABLE FOR ANY DIRECT, INDIRECT, SPECIAL OR CONSEQUENTIAL DAMAGES ARISING OUT OF ANY USE OF THE SOFTWARE OR DOCUMENT.

		The name and trademarks of copyright holders may NOT be used in advertising or publicity pertaining to the work without specific, written prior permission. Title to copyright in this work will at all times remain with copyright holders.

	*/

	/**
	 * Calculates and stores a hue matrix based on the given value.
	 * @param value 0-255
	 */
	public function setHueMatrix(angle:Float)
	{
		if (m_matrix == null) return;

		loadIdentity();

		var lumR = 0.213;
		var lumG = 0.715;
		var lumB = 0.072;

		var cosValue = Math.cos(angle);
		var sinValue = Math.sin(angle);

		var cosBase = [
			[1 - lumR, -lumG, -lumB],
			[-lumR, 1 - lumG, -lumB],
			[-lumR, -lumG, 1 - lumB]
		];
		
		var sinBase = [
			[-lumR, lumR, -lumR],
			[-lumG, lumG, -lumG],
			[-lumB, lumB, -lumB]
		];

		var cosBase = [
			[1 - lumR, -lumG, -lumB],
			[-lumR, 1 - lumG, -lumB],
			[-lumR, -lumG, 1 - lumB]
		];
		
		var sinBase = [
			[-lumR, lumR, -lumR],
			[-lumG, lumG, -lumG],
			[-lumB, lumB, -lumB]
		];

		for (i in 0...3) {
			for (j in 0...3) {
				var baseVal = (i == j) ? 1.0 : 0.0;

				var base = (j == 0) ? lumR : ((j == 1) ? lumG : lumB);
				var cosVal = cosBase[i][j] * cosValue;
				var sinVal = sinBase[i][j] * sinValue;

				m_matrix[i][j] = base + cosVal + sinVal;
			}
		}
	}

	/**
	 * Calculates and returns a flat array of 20 numerical values representing the four matrixes set in this object.
	 * @return An array of 20 items.
	 */
	public function getFlatArray():Array<Float>
	{
		if (m_matrix == null) return null;

		var ptr:Array<Float> = [];
		for (i in 0...4)
		{
			for (j in 0...5)
			{
				ptr.push(m_matrix[i][j]);
			}
		}
		return ptr;
	}
}